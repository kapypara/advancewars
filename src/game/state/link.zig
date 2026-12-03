//! Lifted Advance Wars battle/menu/entity state helpers (`0x0300_4310`, `0x0201_AB34`, etc.).

const std = @import("std");
const rt = @import("runtime");
const abi = @import("../abi.zig");
const battle = @import("../battle.zig");
const bios = @import("../bios.zig");
const campaign = @import("../campaign.zig");
const clusters_low = @import("../legacy/clusters_low.zig");
const clusters_low_2 = @import("../legacy/clusters_low_2.zig");
const co = @import("../co.zig");
const dma = @import("../dma.zig");
const hal = @import("../hal.zig");
const hw = @import("../hw.zig");
const low_peel_1 = @import("../legacy/low_peel_1.zig");
const low_peel_10 = @import("../legacy/low_peel_10.zig");
const low_peel_11 = @import("../legacy/low_peel_11.zig");
const low_peel_14 = @import("../legacy/low_peel_14.zig");
const low_peel_19 = @import("../legacy/low_peel_19.zig");
const low_peel_2 = @import("../legacy/low_peel_2.zig");
const low_peel_3 = @import("../legacy/low_peel_3.zig");
const low_peel_4 = @import("../legacy/low_peel_4.zig");
const low_peel_6 = @import("../legacy/low_peel_6.zig");
const low_peel_8 = @import("../legacy/low_peel_8.zig");
const low_peel_9 = @import("../legacy/low_peel_9.zig");
const main_loop = @import("../main_loop.zig");
const map = @import("../map.zig");
const mem = @import("../mem.zig");
const pathfinding = @import("../pathfinding.zig");
const proc = @import("../proc.zig");
const sound = @import("../sound.zig");
const sprite_anim = @import("../sprite_anim.zig");
const tail_low = @import("../legacy/tail_low.zig");
const turn = @import("../turn.zig");
const types = @import("../types.zig");
const ui = @import("../ui.zig");
const unit = @import("../unit.zig");

/// Byte offset stride for entries in the battle entity/unit info table at `*[0x0828_2CBC]`.
const shared = @import("shared.zig");
const legacy_wrap = @import("legacy_wrap.zig");

/// Advance `link_sio_state_98` timeout table index, wrapping to `0` when entry is `0` (`0x08030010`).
pub fn stepLinkSioBaudOrTimeoutNative() void {
    const next_idx = mem.readU32(types.addr.link_sio_state_98) +% 1;
    mem.writeU32(types.addr.link_sio_state_98, next_idx);
    if (mem.readU32(types.addr.link_timeout_table +% (next_idx << 2)) == 0) {
        mem.writeU32(types.addr.link_sio_state_98, 0);
    }
}
/// Advance `link_sio_state_98` timeout index (`0x08030010`).
pub fn stepLinkSioBaudOrTimeout() callconv(.c) void {
    if (!abi.enter(0x08030010)) return;
    if (comptime hal.config.is_native) {
        stepLinkSioBaudOrTimeoutNative();
        abi.retLr();
        return;
    }
    abi.fetches(14);
    rt.r[2] = types.addr.link_sio_state_98;
    rt.cpuAdd(&rt.r[0], abi.read32(rt.r[2]), 0x1, true);
    abi.write32(rt.r[2], rt.r[0]);
    rt.r[1] = types.addr.link_timeout_table;
    rt.r[0] = abi.read32(rt.r[2]) << 2;
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
    rt.r[0] = abi.read32(rt.r[0]);
    rt.cpuSub(null, rt.r[0], 0x0, true);
    if (rt.CPU_Z) {
        abi.fetches(3);
        abi.write32(rt.r[2], rt.r[0]);
    }
    abi.fetches(3);
    abi.retLr();
}

/// Check 4 SIO words for `0x7FFF` (or `w0 == 0x5FFF`); advance timeout state if any matched (`0x08030034`).
pub fn checkLinkSioWordsAndAdvanceNative(w0: u16, w1: u16, w2: u16, w3: u16) void {
    var count: i32 = 0;
    if (w0 == 0x7FFF or w0 == 0x5FFF) count += 1;
    if (w1 == 0x7FFF or w0 == 0x5FFF) count += 1;
    if (w2 == 0x7FFF or w0 == 0x5FFF) count += 1;
    if (w3 == 0x7FFF or w0 == 0x5FFF) count += 1;
    if (count > 0) stepLinkSioBaudOrTimeoutNative();
}
/// Check 4 SIO words and step baud/timeout state (`0x08030034`).
pub fn checkLinkSioWordsAndAdvance() callconv(.c) void {
    if (!abi.enter(0x08030034)) return;
    if (comptime hal.config.is_native) {
        checkLinkSioWordsAndAdvanceNative(@truncate(rt.r[0]), @truncate(rt.r[1]), @truncate(rt.r[2]), @truncate(rt.r[3]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            shared.pushRegs(&.{ 4, 5, 14 });
            rt.r[4] = @as(u16, @truncate(rt.r[0]));
            rt.r[5] = @as(u16, @truncate(rt.r[1]));
            rt.r[2] = @as(u16, @truncate(rt.r[2]));
            rt.r[3] = @as(u16, @truncate(rt.r[3]));
            rt.r[1] = 0x0;
            rt.r[0] = 0x7FFF;
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(2);
            rt.r[1] = 0x1;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.r[0] = 0x5FFF;
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_Z) continue :blk 3;
            continue :blk 1;
        },
        3 => {
            abi.fetches(4);
            rt.r[0] = 0x7FFF;
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (rt.CPU_Z) continue :blk 5;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            rt.r[0] = 0x5FFF;
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_Z) continue :blk 6;
            continue :blk 5;
        },
        5 => {
            abi.fetches(2);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            rt.r[0] = 0x7FFF;
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (rt.CPU_Z) continue :blk 8;
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            rt.r[0] = 0x5FFF;
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_Z) continue :blk 9;
            continue :blk 8;
        },
        8 => {
            abi.fetches(2);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            continue :blk 9;
        },
        9 => {
            abi.fetches(4);
            rt.r[0] = 0x7FFF;
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (rt.CPU_Z) continue :blk 11;
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            rt.r[0] = 0x5FFF;
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_Z) continue :blk 12;
            continue :blk 11;
        },
        11 => {
            abi.fetches(2);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            continue :blk 12;
        },
        12 => {
            abi.fetches(3);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 14;
            continue :blk 13;
        },
        13 => {
            abi.fetches(3);
            if (!abi.call(stepLinkSioBaudOrTimeout, 0x08030089)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(6);
            shared.popRegsSeq(&.{ 4, 5 });
            shared.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Start Timer 3 with reload `-reload_ticks` (`REG_TM3CNT_L`) and control `0x00C3` (`REG_TM3CNT_H`) (`0x08030098`).
pub fn startLinkTm3TimerNative(reload_ticks: u16) void {
    mem.writeU16(types.addr.reg_tm3cnt_l, 0 -% reload_ticks);
    mem.writeU16(types.addr.reg_tm3cnt_h, 0x00C3);
}
/// Start TM3 link timer (`0x08030098`).
pub fn startLinkTm3Timer() callconv(.c) void {
    if (!abi.enter(0x08030098)) return;
    if (comptime hal.config.is_native) {
        startLinkTm3TimerNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    abi.fetches(9);
    rt.r[1] = types.addr.reg_tm3cnt_l;
    rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
    abi.write16(rt.r[1], @truncate(rt.r[0]));
    rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
    rt.r[0] = 0xC3;
    abi.write16(rt.r[1], @truncate(rt.r[0]));
    abi.retLr();
}

/// Stop TM3 and re-arm `REG_SIOCNT` (`baud_bits | 0x6080`) if link session active (`0x080300AC`).
pub fn onLinkSioIrqTimerRearmNative() void {
    mem.writeU16(types.addr.reg_tm3cnt_h, 0);
    if (mem.readU32(types.addr.link_sio_state_90) != 0 or (mem.readU32(types.addr.link_sio_flags) & 3) == 2) {
        mem.writeU16(types.addr.reg_siocnt, @truncate(mem.readU32(types.addr.link_sio_baud_bits) | 0x6080));
    }
}
/// Stop TM3 and re-arm SIO IRQ (`0x080300AC`).
pub fn onLinkSioIrqTimerRearm() callconv(.c) void {
    if (!abi.enter(0x080300AC)) return;
    if (comptime hal.config.is_native) {
        onLinkSioIrqTimerRearmNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            rt.r[1] = types.addr.reg_tm3cnt_h;
            rt.r[0] = 0x0;
            abi.write16(rt.r[1], 0);
            rt.r[0] = abi.read32(types.addr.link_sio_state_90);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(10);
            rt.r[2] = types.addr.reg_siocnt;
            rt.r[0] = abi.read32(types.addr.link_sio_baud_bits);
            rt.r[3] = 0xC1 << 7;
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.r[0] = rt.r[0] | rt.r[1];
            abi.write16(rt.r[2], @truncate(rt.r[0]));
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(types.addr.link_sio_flags);
            rt.r[1] = 0x3;
            rt.r[0] = rt.r[0] & rt.r[1];
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) continue :blk 3;
            continue :blk 1;
        },
        3 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]);
            return;
        },
        else => unreachable,
    }
}

/// Main multiplay SIO/TM3 IRQ handler: reads `REG_SIOMLT_RECV`, pushes to ring buffers, and sends next word (`0x080300EC`).
pub fn onLinkMultiplayIrqNative() void {
    var has_active_word: u16 = 0;
    mem.writeU32(types.addr.link_sio_active_flag, 1);
    const tm = mem.readU32(types.addr.turn_mode_ptr);
    mem.writeU8(tm +% 0x1A, 0);
    mem.writeU32(types.addr.link_tx_active_flag, 1);
    mem.writeU16(types.addr.reg_tm3cnt_h, 0);

    const siocnt_val = mem.readU16(types.addr.reg_siocnt);
    mem.writeU16(types.addr.link_sio_siocnt_shadow, siocnt_val);
    mem.writeU16(tm +% 0x2, siocnt_val);
    if (mem.readU16(tm +% 0x4) != 6) {
        mem.writeU8(tm +% 0x6, @truncate((siocnt_val >> 4) & 3));
    }

    const recv_lo = mem.readU32(types.addr.reg_siomlt_recv);
    const recv_hi = mem.readU32(types.addr.reg_siomlt_recv +% 4);
    const recv_words = [4]u16{
        @truncate(recv_lo),
        @truncate(recv_lo >> 16),
        @truncate(recv_hi),
        @truncate(recv_hi >> 16),
    };

    mem.writeU16(types.addr.reg_siocnt, @truncate(mem.readU32(types.addr.link_sio_baud_bits) | 0x6000));
    mem.writeU16(types.addr.reg_siomlt_send, 0x7FFF);

    if (mem.readU32(types.addr.link_sio_state_90) != 0) {
        mem.writeU32(types.addr.link_sio_state_90, 2);
        const tm2 = mem.readU32(types.addr.turn_mode_ptr);
        const local_slot: i8 = @bitCast(mem.readU8(tm2 +% 6));
        const local_shift: u32 = @as(u32, @bitCast(@as(i32, local_slot))) & 0xFF;
        mem.writeU8(tm2 +% 8, @truncate(rt.armLsl(1, local_shift)));

        for (0..4) |p_usize| {
            const p: i8 = @intCast(p_usize);
            const w = recv_words[p_usize];
            if (w != 0xFFFF) {
                const tm_cur = mem.readU32(types.addr.turn_mode_ptr);
                if (mem.readU8(tm_cur +% 0xA +% @as(u32, @intCast(p_usize))) == 0) {
                    mem.writeU8(tm_cur +% 0xA +% @as(u32, @intCast(p_usize)), 1);
                }
                const tm_cur2 = mem.readU32(types.addr.turn_mode_ptr);
                mem.writeU8(tm_cur2 +% 8, mem.readU8(tm_cur2 +% 8) | @as(u8, @truncate(@as(u32, 1) << @intCast(p_usize))));
            }
            if (isLinkPlayerConnectedNative(p)) {
                const tm_cur = mem.readU32(types.addr.turn_mode_ptr);
                if (mem.readU16(tm_cur +% 0xE +% (@as(u32, @intCast(p_usize)) << 1)) == 0xFFFF) {
                    mem.writeU8(tm_cur +% 0x16 +% @as(u32, @intCast(p_usize)), mem.readU8(tm_cur +% 0x16 +% @as(u32, @intCast(p_usize))) +% 1);
                } else {
                    mem.writeU8(tm_cur +% 0x16 +% @as(u32, @intCast(p_usize)), 0);
                }
            }
            const tm_cur3 = mem.readU32(types.addr.turn_mode_ptr);
            mem.writeU16(tm_cur3 +% 0xE +% (@as(u32, @intCast(p_usize)) << 1), w);
            const wr_addr = types.addr.link_recv_write_idx +% (@as(u32, @intCast(p_usize)) << 1);
            const wr_idx = mem.readU16(wr_addr);
            mem.writeU16(types.addr.link_recv_ring_buf +% (@as(u32, @intCast(p_usize)) << 1) +% (@as(u32, wr_idx) << 3), w);
            mem.writeU16(wr_addr, (wr_idx +% 1) & 0x3FF);
        }

        const tm3 = mem.readU32(types.addr.turn_mode_ptr);
        if (mem.readU16(tm3 +% 4) > 4) {
            const submode = mem.readU8(tm3 +% 1);
            if (submode == 2) {
                if (mem.readU8(tm3 +% 6) != 0) {
                    const rb = mem.readU32(types.addr.link_ring_buf_ptr);
                    _ = sendLinkSyncWordNative(rb +% 6, 1);
                    mem.writeU16(mem.readU32(types.addr.link_ring_buf_ptr) +% 6, 0x5FFF);
                }
                const rb = mem.readU32(types.addr.link_ring_buf_ptr);
                const row: u32 = @as(u32, mem.readU8(rb +% 4)) << 3;
                for (0..4) |p_usize| {
                    mem.writeU16(rb +% 8 +% row +% (@as(u32, @intCast(p_usize)) << 1), recv_words[p_usize]);
                }
                mem.writeU8(rb +% 4, (mem.readU8(rb +% 4) +% 1) & 0x3F);
            } else if (submode == 1) {
                const tail = mem.readU16(types.addr.link_send_tail_idx);
                const head = mem.readU16(types.addr.link_send_head_idx);
                if (tail != head) {
                    const send_word = mem.readU16(types.addr.link_send_ring_buf +% (@as(u32, head) << 1));
                    mem.writeU16(types.addr.link_send_head_idx, (head +% 1) & 0x1FF);
                    _ = sendLinkSyncWordValueNative(send_word, 1);
                }
                if ((mem.readU32(types.addr.link_sio_flags) & 0xC000) == 0xC000 and mem.readU32(types.addr.link_sio_status) == 0) {
                    const cfg = mem.readU32(types.addr.link_sio_cfg_ptr);
                    const reload = mem.readU16(cfg +% 0xA);
                    if (reload != 0) startLinkTm3TimerNative(reload);
                }
            } else if (submode == 3) {
                if (mem.readU8(tm3 +% 6) != 0) {
                    const rb = mem.readU32(types.addr.link_ring_buf_ptr);
                    _ = sendLinkSyncWordNative(rb +% 6, 1);
                    mem.writeU16(mem.readU32(types.addr.link_ring_buf_ptr) +% 6, 0x5FFF);
                }
                for (0..4) |p_usize| {
                    if (isLinkPlayerConnectedNative(@intCast(p_usize))) {
                        if (recv_words[p_usize] != 0x5678) {
                            has_active_word +%= 1;
                        }
                    }
                }
                if (has_active_word == 0) {
                    mem.writeU16(mem.readU32(types.addr.link_ring_buf_ptr) +% 0x212, 1);
                }
            }
        }
    }

    mem.writeU32(types.addr.link_tx_active_flag, 0);
}
/// Main multiplay SIO/TM3 IRQ exchange (`0x080300EC`).
pub fn onLinkMultiplayIrq() callconv(.c) void {
    if (!abi.enter(0x080300EC)) return;
    if (comptime hal.config.is_native) {
        onLinkMultiplayIrqNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            shared.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            shared.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0xC;
            rt.r[0] = 0x0;
            continue :blk 1;
        },
        1 => {
            abi.fetches(2);
            rt.r[8] = rt.r[0];
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = types.addr.link_sio_active_flag;
            rt.r[4] = 0x1;
            abi.write32(rt.r[0], rt.r[4]);
            rt.r[2] = types.addr.turn_mode_ptr;
            rt.r[0] = abi.read32(rt.r[2]);
            continue :blk 3;
        },
        3 => {
            abi.fetches(20);
            rt.r[1] = rt.r[8];
            abi.write8(rt.r[0] +% 0x1A, @truncate(rt.r[1]));
            abi.write32(types.addr.link_tx_active_flag, rt.r[4]);
            abi.write16(types.addr.reg_tm3cnt_h, @truncate(rt.r[8]));
            rt.r[3] = abi.read32(rt.r[2]);
            rt.r[5] = types.addr.reg_siocnt;
            rt.r[0] = abi.read16(rt.r[5]);
            abi.write16(types.addr.link_sio_siocnt_shadow, @truncate(rt.r[0]));
            abi.write16(rt.r[3] +% 0x2, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[3] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if (rt.CPU_Z) continue :blk 5;
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = (abi.read16(rt.r[3] +% 0x2) >> 4) & 3;
            abi.write8(rt.r[3] +% 0x6, @truncate(rt.r[0]));
            continue :blk 5;
        },
        5 => {
            abi.fetches(20);
            rt.r[0] = types.addr.reg_siomlt_recv;
            rt.r[1] = abi.read32(rt.r[0] +% 0x4);
            rt.r[0] = abi.read32(rt.r[0]);
            abi.write32(rt.r[13], rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            rt.r[0] = abi.read32(types.addr.link_sio_baud_bits);
            rt.r[3] = 0xC0 << 7;
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.r[0] = rt.r[0] | rt.r[1];
            abi.write16(rt.r[5], @truncate(rt.r[0]));
            rt.r[1] = types.addr.reg_siomlt_send;
            rt.r[3] = 0x7FFF;
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.write16(rt.r[1], @truncate(rt.r[0]));
            rt.r[1] = types.addr.link_sio_state_90;
            rt.r[0] = abi.read32(rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 7;
            continue :blk 6;
        },
        6 => {
            continue :blk 8;
        },
        7 => {
            abi.fetches(15);
            rt.r[0] = 0x2;
            abi.write32(rt.r[1], rt.r[0]);
            rt.r[2] = abi.read32(rt.r[2]);
            rt.r[0] = @bitCast(abi.signExtend8(abi.read8(rt.r[2] +% 0x6)));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[1] = rt.armLsl(rt.r[1], rt.r[0] & 0xFF);
            abi.write8(rt.r[2] +% 0x8, @truncate(rt.r[1]));
            rt.r[4] = 0x0;
            rt.r[9] = 0xFFFF;
            rt.r[5] = rt.r[13];
            rt.r[7] = 0x0;
            rt.r[10] = types.addr.link_recv_ring_buf;
            continue :blk 9;
        },
        8 => {
            abi.fetches(14);
            abi.write32(types.addr.link_tx_active_flag, 0);
            rt.r[13] +%= 0xC;
            shared.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            shared.popRegsSeq(&.{ 4, 5, 6, 7 });
            shared.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        9 => {
            abi.fetches(4);
            rt.r[3] = abi.read16(rt.r[5]);
            rt.cpuSub(null, rt.r[3], rt.r[9], true);
            if (rt.CPU_Z) continue :blk 11;
            continue :blk 10;
        },
        10 => {
            abi.fetches(8);
            rt.r[2] = types.addr.turn_mode_ptr;
            rt.r[0] = abi.read32(rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA, true);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 13;
            continue :blk 12;
        },
        11 => {
            abi.fetches(3);
            rt.r[0] = @bitCast(abi.signExtend8(@truncate(rt.r[4])));
            if (!abi.call(isLinkPlayerConnected, 0x080301B5)) return;
            continue :blk 14;
        },
        12 => {
            abi.fetches(4);
            abi.write8(rt.r[1], 0x1);
            continue :blk 13;
        },
        13 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(rt.r[2]);
            rt.r[1] = rt.armLsl(0x1, rt.r[4] & 0xFF);
            rt.r[0] = abi.read8(rt.r[2] +% 0x8);
            rt.r[1] = rt.r[1] | rt.r[0];
            abi.write8(rt.r[2] +% 0x8, @truncate(rt.r[1]));
            continue :blk 11;
        },
        14 => {
            abi.fetches(4);
            rt.r[0] = @as(u8, @truncate(rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) continue :blk 16;
            continue :blk 15;
        },
        15 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(types.addr.turn_mode_ptr);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0xE, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read16(rt.r[0]);
            rt.cpuSub(null, rt.r[0], rt.r[9], true);
            if (!rt.CPU_Z) continue :blk 18;
            continue :blk 17;
        },
        16 => {
            abi.fetches(28);
            rt.r[6] = abi.read32(types.addr.turn_mode_ptr);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0xE, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[1] = abi.read16(rt.r[5]);
            abi.write16(rt.r[0], @truncate(rt.r[1]));
            rt.r[2] = types.addr.link_recv_write_idx;
            rt.cpuAdd(&rt.r[2], rt.r[7], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[2]) << 3;
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[0] +%= rt.r[10];
            rt.r[1] = abi.read16(rt.r[5]);
            abi.write16(rt.r[0], @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], abi.read16(rt.r[2]), 0x1, true);
            abi.write16(rt.r[2], @truncate(rt.r[0]));
            rt.r[1] = abi.read16(rt.r[2]);
            rt.r[1] = rt.r[1] & 0x3FF;
            abi.write16(rt.r[2], @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x2, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 9;
            continue :blk 19;
        },
        17 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x16, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], abi.read8(rt.r[0]), 0x1, true);
            continue :blk 20;
        },
        18 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x16, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[1] = 0x0;
            continue :blk 20;
        },
        19 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (rt.CPU_C and !rt.CPU_Z) continue :blk 22;
            continue :blk 21;
        },
        20 => {
            abi.fetches(2);
            abi.write8(rt.r[0], @truncate(rt.r[1]));
            continue :blk 16;
        },
        21 => {
            continue :blk 8;
        },
        22 => {
            abi.fetches(4);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) continue :blk 24;
            continue :blk 23;
        },
        23 => {
            abi.fetches(3);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z and rt.CPU_N == rt.CPU_V) continue :blk 26;
            continue :blk 25;
        },
        24 => {
            abi.fetches(4);
            rt.r[0] = abi.read8(rt.r[1] +% 0x6);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 28;
            continue :blk 27;
        },
        25 => {
            abi.fetches(3);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) continue :blk 30;
            continue :blk 29;
        },
        26 => {
            abi.fetches(3);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (rt.CPU_Z) continue :blk 32;
            continue :blk 31;
        },
        27 => {
            abi.fetches(6);
            rt.r[4] = types.addr.link_ring_buf_ptr;
            rt.cpuAdd(&rt.r[0], abi.read32(rt.r[4]), 0x6, true);
            rt.r[1] = 0x1;
            if (!abi.call(sendLinkSyncWord, 0x0803030F)) return;
            continue :blk 33;
        },
        28 => {
            abi.fetches(5);
            rt.r[4] = 0x0;
            rt.r[5] = types.addr.link_ring_buf_ptr;
            rt.cpuAdd(&rt.r[6], rt.r[5], 0x0, true);
            rt.r[3] = rt.r[13];
            continue :blk 34;
        },
        29 => {
            continue :blk 8;
        },
        30 => {
            abi.fetches(7);
            rt.r[0] = types.addr.link_send_tail_idx;
            rt.r[3] = types.addr.link_send_head_idx;
            rt.r[1] = abi.read16(rt.r[0]);
            rt.r[0] = abi.read16(rt.r[3]);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) continue :blk 36;
            continue :blk 35;
        },
        31 => {
            continue :blk 8;
        },
        32 => {
            abi.fetches(4);
            rt.r[0] = abi.read8(rt.r[6] +% 0x6);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 38;
            continue :blk 37;
        },
        33 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[4]);
            abi.write16(rt.r[1] +% 0x6, 0x5FFF);
            continue :blk 28;
        },
        34 => {
            abi.fetches(14);
            rt.r[1] = abi.read32(rt.r[6]);
            rt.r[2] = rt.r[4] << 1;
            rt.r[0] = abi.read8(rt.r[1] +% 0x4) << 3;
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[3]);
            abi.write16(rt.r[1], @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 34;
            continue :blk 39;
        },
        35 => {
            abi.fetches(14);
            rt.r[1] = types.addr.link_send_ring_buf;
            rt.r[0] = abi.read16(rt.r[3]) << 1;
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[0]);
            rt.r[0] = rt.r[13] +% 0x8;
            abi.write16(rt.r[0], @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[1], abi.read16(rt.r[3]), 0x1, true);
            abi.write16(rt.r[3], @truncate(rt.r[1]));
            rt.r[2] = abi.read16(rt.r[3]);
            rt.r[1] = 0x1FF & rt.r[2];
            abi.write16(rt.r[3], @truncate(rt.r[1]));
            rt.r[1] = 0x1;
            if (!abi.call(sendLinkSyncWord, 0x080302B9)) return;
            continue :blk 36;
        },
        36 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(types.addr.link_sio_flags);
            rt.r[1] = 0xC0 << 8;
            rt.r[0] = rt.r[0] & rt.r[1];
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) continue :blk 8;
            continue :blk 40;
        },
        37 => {
            abi.fetches(6);
            rt.r[4] = types.addr.link_ring_buf_ptr;
            rt.cpuAdd(&rt.r[0], abi.read32(rt.r[4]), 0x6, true);
            rt.r[1] = 0x1;
            if (!abi.call(sendLinkSyncWord, 0x0803036F)) return;
            continue :blk 41;
        },
        38 => {
            abi.fetches(4);
            rt.r[4] = 0x0;
            rt.r[6] = 0x5678;
            rt.r[5] = rt.r[13];
            continue :blk 42;
        },
        39 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(rt.r[5]);
            rt.cpuAdd(&rt.r[0], abi.read8(rt.r[1] +% 0x4), 0x1, true);
            abi.write8(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[5]);
            rt.r[0] = 0x3F & abi.read8(rt.r[1] +% 0x4);
            abi.write8(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            continue :blk 8;
        },
        40 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(types.addr.link_sio_status);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 8;
            continue :blk 43;
        },
        41 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[4]);
            abi.write16(rt.r[1] +% 0x6, 0x5FFF);
            continue :blk 38;
        },
        42 => {
            abi.fetches(3);
            rt.r[0] = @bitCast(abi.signExtend8(@truncate(rt.r[4])));
            if (!abi.call(isLinkPlayerConnected, 0x08030385)) return;
            continue :blk 44;
        },
        43 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(types.addr.link_sio_cfg_ptr);
            rt.r[0] = abi.read16(rt.r[1] +% 0xA);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 8;
            continue :blk 45;
        },
        44 => {
            abi.fetches(4);
            rt.r[0] = rt.r[0] << 24;
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 47;
            continue :blk 46;
        },
        45 => {
            abi.fetches(2);
            if (!abi.call(startLinkTm3Timer, 0x080302DD)) return;
            continue :blk 48;
        },
        46 => {
            abi.fetches(4);
            rt.r[0] = abi.read16(rt.r[5]);
            rt.cpuSub(null, rt.r[0], rt.r[6], true);
            if (rt.CPU_Z) continue :blk 47;
            continue :blk 49;
        },
        47 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 42;
            continue :blk 50;
        },
        48 => {
            continue :blk 8;
        },
        49 => {
            abi.fetches(4);
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[0] = @as(u16, @truncate(rt.r[0]));
            rt.r[8] = rt.r[0];
            continue :blk 47;
        },
        50 => {
            abi.fetches(3);
            rt.r[1] = rt.r[8];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) continue :blk 8;
            continue :blk 51;
        },
        51 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(types.addr.link_ring_buf_ptr);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x212, true);
            rt.r[1] = 0x1;
            abi.write16(rt.r[0], @truncate(rt.r[1]));
            continue :blk 8;
        },
        else => unreachable,
    }
}

/// Reset link session state, ring cursors, input sync buffers, and action command queues (`0x080303E0`).
pub fn resetLinkSessionStateNative() void {
    mem.writeU32(types.addr.link_tx_active_flag, 0);
    const tm = mem.readU32(types.addr.turn_mode_ptr);
    mem.writeU16(tm +% 0x20, 0);
    mem.writeU16(tm +% 0x22, 0);
    mem.writeU8(tm +% 0x1AAC, 0);
    mem.writeU8(tm +% 0x1AAD, 0);
    mem.writeU8(tm +% 0x1AAE, 0);
    mem.writeU8(tm +% 0x1AAF, 0);
    mem.writeU8(tm +% 0x1A, 0);
    mem.writeU8(tm +% 0x1B, 0);
    mem.writeU8(tm +% 0x1F, 0);

    const rb = mem.readU32(types.addr.link_ring_buf_ptr);
    for (0..4) |p_usize| {
        const p: u32 = @intCast(p_usize);
        mem.writeU8(tm +% 0xA +% p, 0);
        mem.writeU8(tm +% 0x16 +% p, 0);
        mem.writeU16(tm +% 0xE +% (p << 1), 0);
        mem.writeU16(tm +% 0x24 +% (p << 1), 0);
        for (0..64) |frame| {
            const addr_cell = rb +% 8 +% (p << 1) +% (@as(u32, @intCast(frame)) << 3);
            mem.writeU16(addr_cell, mem.readU16(addr_cell) | 0xFFFF);
        }
        const tail_cell = rb +% 0x208 +% (p << 1);
        mem.writeU16(tail_cell, mem.readU16(tail_cell) | 0xFFFF);
        mem.writeU8(types.addr.link_player_ready_counts +% p, 0);
    }

    for (0..128) |i_usize| {
        const i: u32 = @intCast(i_usize);
        mem.writeU8(types.addr.link_recv_staging_buf +% i, 0);
        mem.writeU16(tm +% 0x2C +% (i << 1), 0);
    }

    for (0..32) |slot| {
        const base = tm +% (@as(u32, @intCast(slot)) *% 0x88) +% 0x12C;
        mem.writeU8(base, 0);
        for (0..128) |b| {
            mem.writeU8(base +% 6 +% @as(u32, @intCast(b)), 0);
        }
    }

    for (0..16) |slot| {
        const base = tm +% (@as(u32, @intCast(slot)) *% 0x88) +% 0x122C;
        mem.writeU8(base, 0);
        for (0..128) |b| {
            mem.writeU8(base +% 6 +% @as(u32, @intCast(b)), 0);
        }
    }

    mem.writeU16(types.addr.link_send_tail_idx, 0);
    mem.writeU16(types.addr.link_send_head_idx, 0);
    for (0..0x200) |i| {
        mem.writeU16(types.addr.link_send_ring_buf +% (@as(u32, @intCast(i)) << 1), 0);
    }

    for (0..4) |p_usize| {
        const p: u32 = @intCast(p_usize);
        mem.writeU16(types.addr.link_recv_write_idx +% (p << 1), 0);
        mem.writeU16(types.addr.link_recv_read_idx +% (p << 1), 0);
        for (0..0x400) |j| {
            mem.writeU16(types.addr.link_recv_ring_buf +% (p << 1) +% (@as(u32, @intCast(j)) << 3), 0);
        }
    }
}
/// Reset link session state and ring buffers (`0x080303E0`).
pub fn resetLinkSessionState() callconv(.c) void {
    if (!abi.enter(0x080303E0)) return;
    if (comptime hal.config.is_native) {
        resetLinkSessionStateNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            shared.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            shared.pushRegs(&.{ 5, 6, 7 });
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(types.addr.link_tx_active_flag, rt.r[1]);
            rt.r[3] = types.addr.turn_mode_ptr;
            rt.r[0] = abi.read32(rt.r[3]);
            continue :blk 1;
        },
        1 => {
            abi.fetches(46);
            abi.write16(rt.r[0] +% 0x20, 0);
            abi.write16(rt.r[0] +% 0x22, 0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = abi.read32(rt.r[3]);
            abi.write8(rt.r[0] +% 0x1AAC, 0);
            rt.r[0] = abi.read32(rt.r[3]);
            abi.write8(rt.r[0] +% 0x1AAD, 0);
            rt.r[0] = abi.read32(rt.r[3]);
            abi.write8(rt.r[0] +% 0x1AAE, 0);
            rt.r[0] = abi.read32(rt.r[3]);
            abi.write8(rt.r[0] +% 0x1AAF, 0);
            rt.r[0] = abi.read32(rt.r[3]);
            abi.write8(rt.r[0] +% 0x1A, 0);
            rt.r[0] = abi.read32(rt.r[3]);
            abi.write8(rt.r[0] +% 0x1B, 0);
            rt.r[0] = abi.read32(rt.r[3]);
            abi.write8(rt.r[0] +% 0x1F, 0);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[9] = types.addr.link_player_ready_counts;
            rt.r[10] = types.addr.link_send_tail_idx;
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[8] = types.addr.link_ring_buf_ptr;
            rt.r[12] = 0xFFFF;
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 2;
        },
        2 => {
            abi.fetches(26);
            rt.r[0] = abi.read32(types.addr.turn_mode_ptr);
            abi.write8(rt.r[0] +% 0xA +% rt.r[4], 0);
            rt.r[1] = abi.read32(types.addr.turn_mode_ptr);
            abi.write8(rt.r[1] +% 0x16 +% rt.r[4], 0);
            abi.write16(rt.r[1] +% 0xE +% rt.r[3], 0);
            abi.write16(rt.r[1] +% 0x24 +% rt.r[3], 0);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[5], 0x3F);
            continue :blk 3;
        },
        3 => {
            abi.fetches(14);
            rt.r[7] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[7]) +% 0x8 +% rt.r[2];
            rt.r[0] = abi.read16(rt.r[1]);
            rt.r[7] = rt.r[12];
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[7]);
            abi.write16(rt.r[1], @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x8, true);
            rt.cpuSub(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 3;
            continue :blk 4;
        },
        4 => {
            abi.fetches(22);
            rt.r[1] = abi.read32(rt.r[8]) +% (0x82 << 2) +% rt.r[3];
            abi.setRegNz(&rt.r[0], abi.read16(rt.r[1]) | rt.r[7]);
            abi.write16(rt.r[1], @truncate(rt.r[0]));
            abi.write8(rt.r[4] +% rt.r[9], @truncate(rt.r[6]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 2;
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[5] = types.addr.link_recv_staging_buf;
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[3] = types.addr.turn_mode_ptr;
            continue :blk 6;
        },
        6 => {
            abi.fetches(14);
            abi.write8(rt.r[4] +% rt.r[5], @truncate(rt.r[2]));
            rt.r[0] = abi.read32(rt.r[3]);
            abi.setRegNz(&rt.r[1], rt.r[4] << 1);
            abi.write16(rt.r[0] +% 0x2C +% rt.r[1], @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x7F, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 6;
            continue :blk 7;
        },
        7 => {
            abi.fetches(8);
            rt.r[7] = types.addr.turn_mode_ptr;
            abi.setRegNz(&rt.r[3], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[6], 0x96 << 1);
            abi.setRegNz(&rt.r[5], 0x1F);
            continue :blk 8;
        },
        8 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[7]) +% rt.r[2] +% rt.r[6];
            abi.write8(rt.r[0], @truncate(rt.r[3]));
            abi.setRegNz(&rt.r[4], 0x7F);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x85, true);
            continue :blk 9;
        },
        9 => {
            abi.fetches(7);
            abi.write8(rt.r[0], @truncate(rt.r[3]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 9;
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x88, true);
            rt.cpuSub(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 8;
            continue :blk 11;
        },
        11 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[7] = types.addr.turn_mode_ptr;
            continue :blk 12;
        },
        12 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[6] = 0x122C;
            continue :blk 13;
        },
        13 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[5] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[1] = abi.read32(rt.r[7]) +% rt.r[0];
            abi.write8(rt.r[1], @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[4], 0x7F);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x85, true);
            continue :blk 14;
        },
        14 => {
            abi.fetches(7);
            abi.write8(rt.r[1], @truncate(rt.r[2]));
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 14;
            continue :blk 15;
        },
        15 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[3], 0x0, true);
            rt.cpuSub(null, rt.r[5], 0xF, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 13;
            continue :blk 16;
        },
        16 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[2] = rt.r[10];
            abi.write16(rt.r[2], 0);
            rt.r[7] = types.addr.link_send_head_idx;
            abi.write16(rt.r[7], 0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = types.addr.link_send_ring_buf;
            abi.setRegNz(&rt.r[4], 0x80 << 2);
            continue :blk 17;
        },
        17 => {
            abi.fetches(8);
            abi.write16(rt.r[1], @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) continue :blk 17;
            continue :blk 18;
        },
        18 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[9] = types.addr.link_recv_read_idx;
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[12] = 0x3FF;
            rt.r[8] = types.addr.link_recv_ring_buf;
            rt.r[7] = types.addr.link_recv_write_idx;
            continue :blk 19;
        },
        19 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[3], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[7], true);
            abi.write16(rt.r[0], @truncate(rt.r[6]));
            abi.write16(rt.r[3], @truncate(rt.r[6]));
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x1, true);
            rt.r[2] +%= rt.r[8];
            rt.r[4] = rt.r[12];
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            continue :blk 20;
        },
        20 => {
            abi.fetches(8);
            abi.write16(rt.r[2], @truncate(rt.r[6]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x8, true);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) continue :blk 20;
            continue :blk 21;
        },
        21 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[3], 0x0, true);
            rt.cpuSub(null, rt.r[5], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 19;
            continue :blk 22;
        },
        22 => {
            abi.fetches(9);
            shared.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            shared.popRegsSeq(&.{ 4, 5, 6, 7 });
            shared.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Initialize merged save buffer (`0x0201_CEAC`) and player name table (`0x0201_D15C`) (`0x08030634`).
pub fn initLinkSessionAfterHandshakeNative() void {
    const base = types.addr.link_merged_save_buf;
    for (0..3) |i| mem.writeU8(base +% @as(u32, @intCast(i)), 0);
    for (0..3) |i| mem.writeU8(base +% 3 +% @as(u32, @intCast(i)), 0);
    for (0..23) |i| mem.writeU8(base +% 6 +% @as(u32, @intCast(i)), 0);

    for (0..12) |entry| {
        const off: u32 = @as(u32, @intCast(entry)) << 5;
        const rec = base +% 0x20 +% off;
        mem.writeU16(rec +% 2, 0);
        mem.writeU16(rec, 0);
        mem.writeU8(rec +% 0x15, 0);
        mem.writeU8(rec +% 0x1C, 0);
        mem.writeU8(rec +% 0x1B, 0);
        for (0..17) |b| mem.writeU8(base +% off +% 0x24 +% @as(u32, @intCast(b)), 0);
        for (0..5) |b| mem.writeU8(base +% off +% 0x36 +% @as(u32, @intCast(b)), 0);
    }

    for (0..4) |p| {
        const name_base = types.addr.link_lobby_player_names +% (@as(u32, @intCast(p)) *% 13);
        for (0..13) |b| mem.writeU8(name_base +% @as(u32, @intCast(b)), 0);
    }
}
/// Initialize merged save buffer and lobby player names (`0x08030634`).
pub fn initLinkSessionAfterHandshake() callconv(.c) void {
    if (!abi.enter(0x08030634)) return;
    if (comptime hal.config.is_native) {
        initLinkSessionAfterHandshakeNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            shared.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            shared.pushRegs(&.{ 6, 7 });
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[4] = types.addr.link_merged_save_buf;
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.write8(rt.r[2] +% rt.r[4], @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x2, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 1;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[4] = types.addr.link_merged_save_buf +% 3;
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            abi.write8(rt.r[2] +% rt.r[4], @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x2, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 3;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[4] = types.addr.link_merged_save_buf +% 6;
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 5;
        },
        5 => {
            abi.fetches(8);
            abi.write8(rt.r[2] +% rt.r[4], @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x16, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 5;
            continue :blk 6;
        },
        6 => {
            abi.fetches(14);
            rt.r[0] = types.addr.link_merged_save_buf;
            rt.r[12] = rt.r[0];
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[9] = rt.r[4];
            abi.setRegNz(&rt.r[6], 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[12], 0x20, true);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.setRegNz(&rt.r[7], 0x36);
            rt.r[7] +%= rt.r[12];
            rt.r[8] = rt.r[7];
            abi.setRegNz(&rt.r[1], 0xB);
            continue :blk 7;
        },
        7 => {
            abi.fetches(12);
            abi.write16(rt.r[3] +% 0x2, @truncate(rt.r[6]));
            abi.write16(rt.r[3], @truncate(rt.r[6]));
            rt.r[0] = rt.r[9];
            abi.write8(rt.r[3] +% 0x15, @truncate(rt.r[0]));
            abi.write8(rt.r[3] +% 0x1C, @truncate(rt.r[0]));
            abi.write8(rt.r[3] +% 0x1B, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x10);
            rt.cpuAdd(&rt.r[0], rt.r[12], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            continue :blk 8;
        },
        8 => {
            abi.fetches(7);
            abi.write8(rt.r[0], @truncate(rt.r[6]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 8;
            continue :blk 9;
        },
        9 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[2], 0x4);
            rt.r[7] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            continue :blk 10;
        },
        10 => {
            abi.fetches(7);
            abi.write8(rt.r[0], @truncate(rt.r[4]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 10;
            continue :blk 11;
        },
        11 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x20, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x20, true);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 7;
            continue :blk 12;
        },
        12 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[6] = types.addr.link_lobby_player_names;
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[5], 0xD);
            continue :blk 13;
        },
        13 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[1] *% rt.r[5]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[2], 0xC);
            continue :blk 14;
        },
        14 => {
            abi.fetches(8);
            abi.write8(rt.r[1], @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 14;
            continue :blk 15;
        },
        15 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 13;
            continue :blk 16;
        },
        16 => {
            abi.fetches(8);
            shared.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            shared.popRegsSeq(&.{ 4, 5, 6, 7 });
            shared.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Tick link connection watchdog (`+0x1F` vs `REG_SIOCNT & 8`); returns `1` if `<= 10`, else `0` (`0x080307C8`).
pub fn tickLinkConnectionWatchdogNative() u8 {
    const tm = mem.readU32(types.addr.turn_mode_ptr);
    const old_siocnt = mem.readU16(tm +% 0x2);
    mem.writeU16(tm +% 0x2, 0);
    if ((old_siocnt & 8) != 0 or (mem.readU16(types.addr.reg_siocnt) & 8) != 0) {
        mem.writeU8(tm +% 0x1F, 0);
    } else {
        mem.writeU8(tm +% 0x1F, mem.readU8(tm +% 0x1F) +% 1);
    }
    return if (mem.readU8(mem.readU32(types.addr.turn_mode_ptr) +% 0x1F) <= 10) 1 else 0;
}
/// Tick link connection watchdog (`0x080307C8`).
pub fn tickLinkConnectionWatchdog() callconv(.c) void {
    if (!abi.enter(0x080307C8)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = tickLinkConnectionWatchdogNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            shared.pushRegs(&.{ 4, 14 });
            rt.r[1] = types.addr.turn_mode_ptr;
            rt.r[3] = abi.read32(rt.r[1]);
            rt.r[2] = abi.read16(rt.r[3] +% 0x2);
            abi.write16(rt.r[3] +% 0x2, 0);
            rt.r[4] = 0x8;
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[0] = rt.r[0] & rt.r[2];
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(rt.r[2]);
            abi.write8(rt.r[0] +% 0x1F, 0);
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(types.addr.reg_siocnt);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[0] = rt.r[0] & rt.r[1];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 1;
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(abi.read32(rt.r[2]) +% 0x1F);
            rt.cpuSub(null, rt.r[0], 0xA, true);
            if (rt.CPU_C and !rt.CPU_Z) continue :blk 6;
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], abi.read8(rt.r[3] +% 0x1F), 0x1, true);
            abi.write8(rt.r[3] +% 0x1F, @truncate(rt.r[0]));
            continue :blk 3;
        },
        5 => {
            abi.fetches(2);
            rt.r[0] = 0x1;
            continue :blk 7;
        },
        6 => {
            abi.fetches(2);
            rt.r[0] = 0x0;
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            shared.popRegsSeq(&.{4});
            shared.popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        else => unreachable,
    }
}

inline fn testMaskBitSigned(mask: u8, slot: i8) bool {
    const shift: u8 = @bitCast(slot);
    if (shift >= 8) return false;
    return ((mask >> @as(u3, @intCast(shift))) & 1) != 0;
}

fn checkTurnModeMaskBitAbi(comptime off: u32, comptime set_on_nz: bool) void {
    abi.fetches(11);
    const mask = abi.read8(abi.read32(types.addr.turn_mode_ptr) +% off);
    const s: u32 = @bitCast(abi.signExtend8(@truncate(rt.r[0])));
    const bit = rt.armAsr(mask, s & 0xFF) & 1;
    rt.r[1] = bit;
    rt.cpuSub(null, bit, 0, true);
    if (set_on_nz) {
        rt.r[0] = if (bit != 0) 1 else 0;
    } else {
        rt.r[0] = if (bit == 0) 0 else 1;
    }
    abi.fetches(3);
    abi.retLr();
}

/// Return whether link player `slot` is connected (`turn_mode_ptr[+9]` bit `slot`) (`0x0803081C`).
pub fn isLinkPlayerConnectedNative(slot: i8) bool {
    const mask = mem.readU8(mem.readU32(types.addr.turn_mode_ptr) +% 9);
    return testMaskBitSigned(mask, slot);
}
/// Return whether link player `slot` is connected (`0x0803081C`).
pub fn isLinkPlayerConnected() callconv(.c) void {
    if (!abi.enter(0x0803081C)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(isLinkPlayerConnectedNative(@bitCast(@as(u8, @truncate(rt.r[0])))));
        abi.retLr();
        return;
    }
    checkTurnModeMaskBitAbi(9, true);
}

/// Return whether link player `slot` bit is set in `turn_mode_ptr[+8]` (`0x0803083C`).
pub fn isLinkPlayerMask8BitSetNative(slot: i8) bool {
    const mask = mem.readU8(mem.readU32(types.addr.turn_mode_ptr) +% 8);
    return testMaskBitSigned(mask, slot);
}
/// Return whether link player `slot` bit is set in `turn_mode_ptr[+8]` (`0x0803083C`).
pub fn isLinkPlayerMask8BitSet() callconv(.c) void {
    if (!abi.enter(0x0803083C)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(isLinkPlayerMask8BitSetNative(@bitCast(@as(u8, @truncate(rt.r[0])))));
        abi.retLr();
        return;
    }
    checkTurnModeMaskBitAbi(8, false);
}

/// Return `true` iff all connected players (`mask == 3/7/0xF`) are in state `5` (`0x0803085C`).
pub fn areAllConnectedPlayersReadyNative() bool {
    const tm = mem.readU32(types.addr.turn_mode_ptr);
    var ready_cnt: u32 = 0;
    for (0..4) |i| {
        if (mem.readU8(tm +% 0xA +% @as(u32, @intCast(i))) == 5) {
            ready_cnt +%= 1;
        }
    }
    const mask = mem.readU8(tm +% 9);
    return (mask == 3 and ready_cnt == 2) or (mask == 7 and ready_cnt == 3) or (mask == 0xF and ready_cnt == 4);
}
/// Check whether all connected link players are ready (`0x0803085C`).
pub fn areAllConnectedPlayersReady() callconv(.c) void {
    if (!abi.enter(0x0803085C)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(areAllConnectedPlayersReadyNative());
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            shared.pushRegs(&.{ 4, 14 });
            rt.r[2] = 0x0;
            rt.r[1] = 0x0;
            rt.r[4] = types.addr.turn_mode_ptr;
            rt.cpuAdd(&rt.r[3], abi.read32(rt.r[4]), 0xA, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[3] +% rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if (!rt.CPU_Z) continue :blk 3;
            continue :blk 2;
        },
        2 => {
            abi.fetches(2);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[1], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 1;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[4]);
            rt.r[0] = abi.read8(rt.r[1] +% 0x9);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (!rt.CPU_Z) continue :blk 6;
            continue :blk 5;
        },
        5 => {
            abi.fetches(3);
            rt.cpuSub(null, rt.r[2], 0x2, true);
            if (rt.CPU_Z) continue :blk 7;
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            rt.r[0] = abi.read8(rt.r[1] +% 0x9);
            rt.cpuSub(null, rt.r[0], 0x7, true);
            if (!rt.CPU_Z) continue :blk 9;
            continue :blk 8;
        },
        7 => {
            abi.fetches(2);
            rt.r[0] = 0x1;
            continue :blk 10;
        },
        8 => {
            abi.fetches(3);
            rt.cpuSub(null, rt.r[2], 0x3, true);
            if (rt.CPU_Z) continue :blk 7;
            continue :blk 9;
        },
        9 => {
            abi.fetches(4);
            rt.r[0] = abi.read8(rt.r[1] +% 0x9);
            rt.cpuSub(null, rt.r[0], 0xF, true);
            if (!rt.CPU_Z) continue :blk 12;
            continue :blk 11;
        },
        10 => {
            abi.fetches(5);
            shared.popRegsSeq(&.{4});
            shared.popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        11 => {
            abi.fetches(3);
            rt.cpuSub(null, rt.r[2], 0x4, true);
            if (!rt.CPU_Z) continue :blk 12;
            continue :blk 7;
        },
        12 => {
            abi.fetches(2);
            rt.r[0] = 0x0;
            continue :blk 10;
        },
        else => unreachable,
    }
}

/// Return local link player slot `i8(turn_mode_ptr[+6])` (`0x080308AC`).
pub fn getLocalLinkPlayerSlotNative() i8 {
    return @bitCast(mem.readU8(mem.readU32(types.addr.turn_mode_ptr) +% 6));
}
/// Return local link player slot (`0x080308AC`).
pub fn getLocalLinkPlayerSlot() callconv(.c) void {
    if (!abi.enter(0x080308AC)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @bitCast(@as(i32, getLocalLinkPlayerSlotNative()));
        abi.retLr();
        return;
    }
    abi.fetches(7);
    const val = abi.signExtend8(abi.read8(abi.read32(types.addr.turn_mode_ptr) +% 6));
    rt.r[0] = @bitCast(val);
    abi.retLr();
}

/// Count set bits `0..3` in `turn_mode_ptr[+8]` (`0x080308BC`).
pub fn buildConnectedLinkMaskFrom8Native() i8 {
    var count: u8 = 0;
    for (0..4) |i| {
        if (isLinkPlayerMask8BitSetNative(@intCast(i))) {
            count +%= 1;
        }
    }
    return @bitCast(count);
}
/// Count active players in `turn_mode_ptr[+8]` (`0x080308BC`).
pub fn buildConnectedLinkMaskFrom8() callconv(.c) void {
    if (!abi.enter(0x080308BC)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @bitCast(@as(i32, buildConnectedLinkMaskFrom8Native()));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            shared.pushRegs(&.{ 4, 5, 14 });
            rt.r[5] = 0x0;
            rt.r[4] = 0x0;
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            rt.r[0] = @bitCast(abi.signExtend8(@truncate(rt.r[4])));
            if (!abi.call(isLinkPlayerMask8BitSet, 0x080308CB)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            rt.r[0] = @as(u8, @truncate(rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) continue :blk 4;
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = rt.r[5] << 24;
            rt.r[1] = 0x80 << 17;
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[5] = rt.r[0] >> 24;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 1;
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            rt.r[0] = @bitCast(abi.signExtend8(@truncate(rt.r[5])));
            shared.popRegsSeq(&.{ 4, 5 });
            shared.popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        else => unreachable,
    }
}

/// Count connected players `0..3` via `isLinkPlayerConnectedNative`, storing & returning count in `turn_mode_ptr[+7]` (`0x080308EC`).
pub fn countConnectedLinkPlayersNative() i8 {
    const tm = mem.readU32(types.addr.turn_mode_ptr);
    mem.writeU8(tm +% 7, 0);
    for (0..4) |i| {
        if (isLinkPlayerConnectedNative(@intCast(i))) {
            const tm_cur = mem.readU32(types.addr.turn_mode_ptr);
            mem.writeU8(tm_cur +% 7, mem.readU8(tm_cur +% 7) +% 1);
        }
    }
    return @bitCast(mem.readU8(mem.readU32(types.addr.turn_mode_ptr) +% 7));
}
/// Count connected players into `turn_mode_ptr[+7]` (`0x080308EC`).
pub fn countConnectedLinkPlayers() callconv(.c) void {
    if (!abi.enter(0x080308EC)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @bitCast(@as(i32, countConnectedLinkPlayersNative()));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            shared.pushRegs(&.{ 4, 14 });
            rt.r[1] = abi.read32(types.addr.turn_mode_ptr);
            abi.write8(rt.r[1] +% 0x7, 0);
            rt.r[4] = 0x0;
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            rt.r[0] = @bitCast(abi.signExtend8(@truncate(rt.r[4])));
            if (!abi.call(isLinkPlayerConnected, 0x08030903)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            rt.r[0] = @as(u8, @truncate(rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) continue :blk 4;
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(types.addr.turn_mode_ptr);
            rt.cpuAdd(&rt.r[0], abi.read8(rt.r[1] +% 0x7), 0x1, true);
            abi.write8(rt.r[1] +% 0x7, @truncate(rt.r[0]));
            continue :blk 4;
        },
        4 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            continue :blk 5;
        },
        5 => {
            abi.fetches(2);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 1;
            continue :blk 6;
        },
        6 => {
            abi.fetches(9);
            rt.r[0] = @bitCast(abi.signExtend8(abi.read8(abi.read32(types.addr.turn_mode_ptr) +% 0x7)));
            shared.popRegsSeq(&.{4});
            shared.popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        else => unreachable,
    }
}

/// Enqueue `payload_len` bytes from `pkt_ptr` with `0x4FFF` header & checksum into `link_send_ring_buf` (`0x0803093C`).
pub fn enqueueLinkSendPacketNative(pkt_ptr: u32, payload_len: u16) i32 {
    const halfwords: i32 = @intCast(payload_len >> 1);
    var tail: u32 = mem.readU16(types.addr.link_send_tail_idx);
    var checksum: u16 = @truncate(@as(u32, @intCast(halfwords)) +% 0x4FFF);

    mem.writeU16(types.addr.link_send_ring_buf +% (tail << 1), 0x4FFF);
    tail = (tail +% 1) & 0x1FF;
    if (tail == mem.readU16(types.addr.link_send_head_idx)) return -1;

    mem.writeU16(types.addr.link_send_ring_buf +% (tail << 1), @truncate(@as(u32, @intCast(halfwords))));
    tail = (tail +% 1) & 0x1FF;
    if (tail == mem.readU16(types.addr.link_send_head_idx)) return -1;

    if (halfwords > 0) {
        var i: i32 = 0;
        while (i < halfwords) : (i += 1) {
            const w = mem.readU16(pkt_ptr +% (@as(u32, @intCast(i)) << 1));
            checksum = @truncate(@as(u32, w) *% @as(u32, @intCast(i + 1)) +% checksum);
        }
    }

    mem.writeU16(types.addr.link_send_ring_buf +% (tail << 1), checksum);
    tail = (tail +% 1) & 0x1FF;
    if (tail == mem.readU16(types.addr.link_send_head_idx)) return -1;

    if (halfwords > 0) {
        var i: i32 = 0;
        while (i < halfwords) : (i += 1) {
            const w = mem.readU16(pkt_ptr +% (@as(u32, @intCast(i)) << 1));
            mem.writeU16(types.addr.link_send_ring_buf +% (tail << 1), w);
            tail = (tail +% 1) & 0x1FF;
            if (tail == mem.readU16(types.addr.link_send_head_idx)) return -1;
        }
    }

    mem.writeU16(types.addr.link_send_tail_idx, @truncate(tail));
    return halfwords;
}
/// Enqueue packet into `link_send_ring_buf` (`0x0803093C`).
pub fn enqueueLinkSendPacket() callconv(.c) void {
    if (!abi.enter(0x0803093C)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @bitCast(enqueueLinkSendPacketNative(rt.r[0], @truncate(rt.r[1])));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(26);
            shared.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            shared.pushRegs(&.{ 5, 6, 7 });
            rt.r[10] = rt.r[0];
            rt.r[1] = rt.r[1] << 16;
            rt.r[3] = types.addr.link_send_tail_idx;
            rt.cpuAdd(&rt.r[5], abi.read16(rt.r[3]), 0x0, true);
            rt.r[6] = rt.r[1] >> 17;
            rt.r[1] = 0x4FFF;
            rt.cpuAdd(&rt.r[7], rt.r[6], rt.r[1], true);
            rt.r[2] = types.addr.link_send_ring_buf;
            abi.write16((rt.r[5] << 1) +% rt.r[2], @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.r[4] = 0x1FF;
            rt.r[5] = rt.r[5] & rt.r[4];
            rt.r[0] = types.addr.link_send_head_idx;
            rt.r[1] = abi.read16(rt.r[0]);
            rt.r[8] = rt.r[2];
            rt.r[9] = rt.r[0];
            rt.cpuSub(null, rt.r[5], rt.r[1], true);
            if (rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], 0, 1, true);
            continue :blk 3;
        },
        2 => {
            abi.fetches(14);
            rt.r[0] = (rt.r[5] << 1) +% rt.r[8];
            abi.write16(rt.r[0], @truncate(rt.r[6]));
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.r[5] = rt.r[5] & rt.r[4];
            rt.r[0] = abi.read16(rt.r[9]);
            rt.r[2] = rt.r[5] << 1;
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x1, true);
            rt.r[12] = rt.r[3];
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (rt.CPU_Z) continue :blk 1;
            continue :blk 4;
        },
        3 => {
            abi.fetches(11);
            shared.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            shared.popRegsSeq(&.{ 4, 5, 6, 7 });
            shared.popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        4 => {
            abi.fetches(3);
            rt.r[3] = 0x0;
            rt.cpuSub(null, rt.r[3], rt.r[6], true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 6;
            continue :blk 5;
        },
        5 => {
            abi.fetches(2);
            rt.r[4] = rt.r[10];
            continue :blk 7;
        },
        6 => {
            abi.fetches(14);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            abi.write16(rt.r[0], @truncate(rt.r[7]));
            rt.r[1] = 0x1FF;
            rt.r[5] = rt.r[1] & rt.r[12];
            rt.r[0] = abi.read16(rt.r[9]);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (!rt.CPU_Z) continue :blk 8;
            continue :blk 1;
        },
        7 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x1, true);
            rt.r[0] = abi.read16(rt.r[4]) *% rt.r[1];
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[7] = @as(u16, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[3], rt.r[6], true);
            if (rt.CPU_N != rt.CPU_V) continue :blk 7;
            continue :blk 6;
        },
        8 => {
            abi.fetches(3);
            rt.r[3] = 0x0;
            rt.cpuSub(null, rt.r[3], rt.r[6], true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 10;
            continue :blk 9;
        },
        9 => {
            abi.fetches(4);
            rt.r[12] = rt.r[8];
            rt.r[8] = rt.r[1];
            rt.r[4] = rt.r[10];
            rt.r[7] = rt.r[9];
            continue :blk 11;
        },
        10 => {
            abi.fetches(2);
            rt.r[1] = types.addr.link_send_tail_idx;
            continue :blk 12;
        },
        11 => {
            abi.fetches(4);
            rt.r[0] = (rt.r[5] << 1) +% rt.r[12];
            rt.r[1] = abi.read16(rt.r[4]);
            continue :blk 13;
        },
        12 => {
            abi.fetches(4);
            abi.write16(rt.r[1], @truncate(rt.r[5]));
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            continue :blk 3;
        },
        13 => {
            abi.fetches(10);
            abi.write16(rt.r[0], @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.r[5] = rt.r[5] & rt.r[8];
            rt.r[0] = abi.read16(rt.r[7]);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (rt.CPU_Z) continue :blk 1;
            continue :blk 14;
        },
        14 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], rt.r[6], true);
            if (rt.CPU_N != rt.CPU_V) continue :blk 11;
            continue :blk 10;
        },
        else => unreachable,
    }
}

/// Dequeue packet for `player_slot` into `out_buf`, verifying header & checksum; returns byte length or `-2`/`-3`/`-4` (`0x08030A20`).
pub fn dequeueLinkRecvPacketNative(player_slot: i8, out_buf: u32) i16 {
    const slot_off: u32 = @bitCast(@as(i32, player_slot) *% 2);
    const rd_addr = types.addr.link_recv_read_idx +% slot_off;
    const wr_addr = types.addr.link_recv_write_idx +% slot_off;
    const ring_base = types.addr.link_recv_ring_buf +% slot_off;

    if (mem.readU16(rd_addr) == mem.readU16(wr_addr)) return -2;

    if (mem.readU16(ring_base +% (@as(u32, mem.readU16(rd_addr)) << 3)) != 0x4FFF) {
        if (mem.readU16(rd_addr) == mem.readU16(wr_addr)) return -4;
        while (true) {
            const next_rd = (mem.readU16(rd_addr) +% 1) & 0x3FF;
            mem.writeU16(rd_addr, next_rd);
            if (mem.readU16(ring_base +% (@as(u32, next_rd) << 3)) == 0x4FFF) {
                if (next_rd != mem.readU16(wr_addr)) break;
            }
            if (next_rd == mem.readU16(wr_addr)) return -4;
        }
    }

    const rd = mem.readU16(rd_addr);
    const wr = mem.readU16(wr_addr);
    const diff: u16 = if (wr >= rd) wr -% rd else wr -% (rd +% 0xFC00);
    const avail: i32 = @as(i16, @bitCast(diff));
    if (avail <= 1) return -4;

    const len_idx: u16 = if (rd +% 1 > 0x3FF) 0 else rd +% 1;
    const word_count_u16 = mem.readU16(ring_base +% (@as(u32, len_idx) << 3));
    const word_count: i32 = @as(i16, @bitCast(word_count_u16));
    if (word_count > 0x80) {
        mem.writeU16(rd_addr, (mem.readU16(rd_addr) +% 1) & 0x3FF);
        return -4;
    }

    if (word_count + 3 > avail) return -2;

    var cur_rd: u16 = (mem.readU16(rd_addr) +% 2) & 0x3FF;
    mem.writeU16(rd_addr, cur_rd);
    const expected_csum = mem.readU16(ring_base +% (@as(u32, cur_rd) << 3));
    cur_rd = (cur_rd +% 1) & 0x3FF;
    mem.writeU16(rd_addr, cur_rd);

    var csum: u16 = @truncate(@as(u32, @bitCast(word_count +% 0x4FFF)));
    if (word_count > 0) {
        var i: i32 = 0;
        while (i < word_count) : (i += 1) {
            const w = mem.readU16(ring_base +% (@as(u32, cur_rd) << 3));
            csum = @truncate(@as(u32, w) *% @as(u32, @intCast(i + 1)) +% csum);
            mem.writeU16(out_buf +% (@as(u32, @intCast(i)) << 1), w);
            cur_rd = (cur_rd +% 1) & 0x3FF;
            mem.writeU16(rd_addr, cur_rd);
        }
    }

    if (csum != expected_csum) return -3;
    return @bitCast(@as(u16, @truncate(@as(u32, word_count_u16) << 1)));
}
/// Dequeue packet from `link_recv_ring_buf` (`0x08030A20`).
pub fn dequeueLinkRecvPacket() callconv(.c) void {
    if (!abi.enter(0x08030A20)) return;
    if (comptime hal.config.is_native) {
        const res = dequeueLinkRecvPacketNative(@bitCast(@as(u8, @truncate(rt.r[0]))), rt.r[1]);
        rt.r[0] = @bitCast(@as(i32, res));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(25);
            shared.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            shared.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            abi.write32(rt.r[13], rt.r[1]);
            rt.r[0] = rt.r[0] << 24;
            rt.r[8] = 0x0;
            rt.r[3] = types.addr.link_recv_read_idx;
            rt.r[10] = rt.r[0] >> 24;
            rt.r[4] = rt.asrConst(rt.r[0], 23);
            rt.cpuAdd(&rt.r[5], rt.r[4], rt.r[3], true);
            rt.cpuAdd(&rt.r[6], rt.r[4], types.addr.link_recv_write_idx, true);
            rt.r[2] = abi.read16(rt.r[5]);
            rt.r[0] = abi.read16(rt.r[6]);
            rt.r[9] = rt.r[3];
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[1] = abi.read16(rt.r[5]) << 3;
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], types.addr.link_recv_ring_buf, true);
            rt.r[1] = abi.read16(rt.r[1]);
            rt.r[7] = 0x4FFF;
            rt.cpuSub(null, rt.r[1], rt.r[7], true);
            if (rt.CPU_Z) continue :blk 4;
            continue :blk 3;
        },
        2 => {
            continue :blk 5;
        },
        3 => {
            abi.fetches(4);
            rt.r[1] = abi.read16(rt.r[5]);
            rt.r[0] = abi.read16(rt.r[6]);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) continue :blk 7;
            continue :blk 6;
        },
        4 => {
            abi.fetches(12);
            rt.r[2] = rt.r[10] << 24;
            rt.r[0] = rt.asrConst(rt.r[2], 23);
            rt.cpuAdd(&rt.r[4], rt.r[0], types.addr.link_recv_write_idx, true);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[9], true);
            rt.r[1] = abi.read16(rt.r[4]);
            rt.r[0] = abi.read16(rt.r[3]);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_C) continue :blk 9;
            continue :blk 8;
        },
        5 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], 0, 2, true);
            continue :blk 10;
        },
        6 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.r[12] = types.addr.link_recv_ring_buf;
            rt.r[5] = 0x3FF;
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x0, true);
            continue :blk 11;
        },
        7 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], 0, 4, true);
            continue :blk 12;
        },
        8 => {
            abi.fetches(5);
            rt.r[1] = abi.read16(rt.r[3]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xFFFFFC00, true);
            rt.r[0] = abi.read16(rt.r[4]);
            continue :blk 13;
        },
        9 => {
            abi.fetches(3);
            rt.r[0] = abi.read16(rt.r[4]);
            rt.r[1] = abi.read16(rt.r[3]);
            continue :blk 13;
        },
        10 => {
            abi.fetches(12);
            rt.r[13] +%= 0x4;
            shared.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            shared.popRegsSeq(&.{ 4, 5, 6, 7 });
            shared.popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        11 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[0], abi.read16(rt.r[2]), 0x1, true);
            abi.write16(rt.r[2], @truncate(rt.r[0]));
            rt.r[0] = rt.r[5] & abi.read16(rt.r[2]);
            abi.write16(rt.r[2], @truncate(rt.r[0]));
            rt.r[0] = (abi.read16(rt.r[2]) << 3) +% rt.r[3] +% rt.r[12];
            rt.cpuSub(null, abi.read16(rt.r[0]), rt.r[7], true);
            if (!rt.CPU_Z) continue :blk 15;
            continue :blk 14;
        },
        12 => {
            continue :blk 10;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = @as(u32, @as(u16, @truncate(rt.r[0]))) << 16;
            continue :blk 16;
        },
        14 => {
            abi.fetches(4);
            rt.r[1] = abi.read16(rt.r[2]);
            rt.r[0] = abi.read16(rt.r[4]);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) continue :blk 4;
            continue :blk 15;
        },
        15 => {
            abi.fetches(4);
            rt.r[1] = abi.read16(rt.r[2]);
            rt.r[0] = abi.read16(rt.r[4]);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) continue :blk 11;
            continue :blk 17;
        },
        16 => {
            abi.fetches(4);
            rt.r[1] = rt.asrConst(rt.r[0], 16);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (!rt.CPU_Z and rt.CPU_N == rt.CPU_V) continue :blk 18;
            continue :blk 7;
        },
        17 => {
            continue :blk 7;
        },
        18 => {
            abi.fetches(8);
            rt.r[0] = rt.asrConst(rt.r[2], 23);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[9], true);
            rt.cpuAdd(&rt.r[0], abi.read16(rt.r[4]), 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x3FF, true);
            if (!rt.CPU_Z and rt.CPU_N == rt.CPU_V) continue :blk 20;
            continue :blk 19;
        },
        19 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], abi.read16(rt.r[4]), 0x1, true);
            rt.r[0] = @as(u16, @truncate(rt.r[0]));
            continue :blk 21;
        },
        20 => {
            abi.fetches(2);
            rt.r[0] = 0x0;
            continue :blk 21;
        },
        21 => {
            abi.fetches(11);
            rt.r[4] = rt.asrConst(rt.r[2], 23);
            rt.r[0] = (rt.r[0] << 3) +% rt.r[4] +% types.addr.link_recv_ring_buf;
            rt.r[0] = abi.read16(rt.r[0]);
            rt.r[10] = rt.r[0];
            rt.r[6] = rt.asrConst(rt.r[0] << 16, 16);
            rt.cpuSub(null, rt.r[6], 0x80, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 23;
            continue :blk 22;
        },
        22 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[9], true);
            rt.cpuAdd(&rt.r[0], abi.read16(rt.r[1]), 0x1, true);
            abi.write16(rt.r[1], @truncate(rt.r[0]));
            rt.r[0] = 0x3FF & abi.read16(rt.r[1]);
            abi.write16(rt.r[1], @truncate(rt.r[0]));
            continue :blk 7;
        },
        23 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x3, true);
            rt.r[0] = rt.asrConst(rt.r[5], 16);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 24;
            continue :blk 5;
        },
        24 => {
            abi.fetches(26);
            rt.cpuAdd(&rt.r[2], rt.r[4], rt.r[9], true);
            rt.cpuAdd(&rt.r[0], abi.read16(rt.r[2]), 0x2, true);
            abi.write16(rt.r[2], @truncate(rt.r[0]));
            rt.r[12] = 0x3FF;
            rt.r[0] = rt.r[12] & abi.read16(rt.r[2]);
            abi.write16(rt.r[2], @truncate(rt.r[0]));
            rt.r[9] = abi.read16((abi.read16(rt.r[2]) << 3) +% rt.r[4] +% types.addr.link_recv_ring_buf);
            rt.cpuAdd(&rt.r[0], abi.read16(rt.r[2]), 0x1, true);
            abi.write16(rt.r[2], @truncate(rt.r[0]));
            rt.r[0] = rt.r[12] & abi.read16(rt.r[2]);
            abi.write16(rt.r[2], @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x4FFF, true);
            rt.r[0] = @bitCast(abi.signExtend16(@truncate(rt.r[8])));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[8] = @as(u16, @truncate(rt.r[0]));
            rt.r[1] = 0x0;
            rt.cpuSub(null, rt.r[1], rt.r[6], true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 26;
            continue :blk 25;
        },
        25 => {
            abi.fetches(5);
            rt.r[7] = types.addr.link_recv_ring_buf;
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[2], 0x0, true);
            rt.r[4] = abi.read32(rt.r[13]);
            continue :blk 27;
        },
        26 => {
            abi.fetches(2);
            rt.cpuSub(null, rt.r[8], rt.r[9], true);
            if (!rt.CPU_Z) continue :blk 29;
            continue :blk 28;
        },
        27 => {
            abi.fetches(23);
            rt.r[0] = abi.read16((abi.read16(rt.r[3]) << 3) +% rt.r[5] +% rt.r[7]);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x1, true);
            rt.r[0] = (rt.r[0] *% rt.r[2]) +% rt.r[8];
            rt.r[8] = @as(u16, @truncate(rt.r[0]));
            rt.r[0] = abi.read16((abi.read16(rt.r[3]) << 3) +% rt.r[5] +% rt.r[7]);
            abi.write16(rt.r[4], @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], abi.read16(rt.r[3]), 0x1, true);
            abi.write16(rt.r[3], @truncate(rt.r[0]));
            rt.r[0] = rt.r[12] & abi.read16(rt.r[3]);
            abi.write16(rt.r[3], @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[1], rt.r[6], true);
            if (rt.CPU_N != rt.CPU_V) continue :blk 27;
            continue :blk 26;
        },
        28 => {
            abi.fetches(4);
            rt.r[0] = rt.asrConst(rt.r[10] << 17, 16);
            continue :blk 10;
        },
        29 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], 0, 3, true);
            continue :blk 10;
        },
        else => unreachable,
    }
}

pub fn sendLinkSyncWordValueNative(word: u16, start_tm3: i32) i32 {
    if (@as(i32, @bitCast(mem.readU32(types.addr.link_sio_status))) > 3) return -4;
    while (true) {
        mem.writeU16(types.addr.reg_siomlt_send, word);
        if (mem.readU16(types.addr.reg_siomlt_send) == word) break;
    }
    if (mem.readU32(types.addr.link_sio_status) == 0) {
        const cfg = mem.readU32(types.addr.link_sio_cfg_ptr);
        const should_kick = (mem.readU16(cfg +% 0xA) == 0) or
            (mem.readU32(types.addr.link_sio_state_88) == 0) or
            (start_tm3 < 0);
        if (should_kick) {
            const reload: u32 = if ((mem.readU32(types.addr.link_sio_flags) & 0x800) != 0)
                mem.readU32(types.addr.link_timeout_table +% (mem.readU32(types.addr.link_sio_state_98) << 2))
            else
                0;
            if (reload != 0) {
                startLinkTm3TimerNative(@truncate(reload));
            } else {
                mem.writeU16(types.addr.reg_siocnt, @truncate(mem.readU32(types.addr.link_sio_baud_bits) | 0x6080));
            }
        }
    }
    mem.writeU32(types.addr.link_sio_state_88, 1);
    return 5;
}

/// Write `*word_ptr` to `REG_SIOMLT_SEND` (polling echo) and kick `REG_SIOCNT` or TM3 (`0x08030C28`).
pub fn sendLinkSyncWordNative(word_ptr: u32, start_tm3: i32) i32 {
    if (@as(i32, @bitCast(mem.readU32(types.addr.link_sio_status))) > 3) return -4;
    return sendLinkSyncWordValueNative(mem.readU16(word_ptr), start_tm3);
}
/// Send link sync word via `REG_SIOMLT_SEND` (`0x08030C28`).
pub fn sendLinkSyncWord() callconv(.c) void {
    if (!abi.enter(0x08030C28)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @bitCast(sendLinkSyncWordNative(rt.r[0], @bitCast(rt.r[1])));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            shared.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            rt.r[3] = types.addr.link_sio_status;
            rt.r[1] = abi.read32(rt.r[3]);
            rt.cpuSub(null, rt.r[1], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(2);
            rt.r[1] = types.addr.reg_siomlt_send;
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], 0, 4, true);
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            rt.r[0] = abi.read16(rt.r[2]);
            abi.write16(rt.r[1], @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[1]);
            rt.r[5] = abi.read16(rt.r[2]);
            rt.cpuSub(null, rt.r[0], rt.r[5], true);
            if (!rt.CPU_Z) continue :blk 3;
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            shared.popRegsSeq(&.{ 4, 5 });
            shared.popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        5 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 7;
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            rt.r[1] = 0x0;
            rt.r[0] = abi.read16(abi.read32(types.addr.link_sio_cfg_ptr) +% 0xA);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 9;
            continue :blk 8;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = 0x1;
            abi.write32(types.addr.link_sio_state_88, rt.r[0]);
            rt.r[0] = 0x5;
            continue :blk 4;
        },
        8 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(types.addr.link_sio_state_88);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 11;
            continue :blk 10;
        },
        9 => {
            abi.fetches(2);
            rt.r[1] = 0x1;
            continue :blk 12;
        },
        10 => {
            abi.fetches(2);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 12;
            continue :blk 13;
        },
        11 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(types.addr.link_sio_flags);
            rt.r[1] = 0x80 << 4;
            rt.r[0] = rt.r[0] & rt.r[1];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 15;
            continue :blk 14;
        },
        12 => {
            abi.fetches(2);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) continue :blk 7;
            continue :blk 11;
        },
        13 => {
            continue :blk 11;
        },
        14 => {
            abi.fetches(7);
            rt.r[1] = types.addr.link_timeout_table;
            rt.r[0] = abi.read32(types.addr.link_sio_state_98) << 2;
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[0]);
            continue :blk 16;
        },
        15 => {
            abi.fetches(2);
            rt.r[1] = 0x0;
            continue :blk 16;
        },
        16 => {
            abi.fetches(2);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) continue :blk 18;
            continue :blk 17;
        },
        17 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            if (!abi.call(startLinkTm3Timer, 0x08030CBD)) return;
            continue :blk 19;
        },
        18 => {
            abi.fetches(9);
            rt.r[2] = types.addr.reg_siocnt;
            rt.r[0] = abi.read32(types.addr.link_sio_baud_bits);
            rt.r[3] = 0xC1 << 7;
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.r[0] = rt.r[0] | rt.r[1];
            abi.write16(rt.r[2], @truncate(rt.r[0]));
            continue :blk 7;
        },
        19 => {
            continue :blk 7;
        },
        else => unreachable,
    }
}

/// Read 4 player words from `link_recv_ring_buf` (or `0x7FFF` if `link_sio_state_90 == 1` / ring empty) (`0x08030CE8`).
pub fn readLinkRecvFrameWordsNative(unused_r0: u32, out_words_ptr: u32) i32 {
    _ = unused_r0;
    if (mem.readU32(types.addr.link_sio_state_90) == 1) {
        for (0..4) |i| mem.writeU16(out_words_ptr +% (@as(u32, @intCast(i)) << 1), 0x7FFF);
        return 5;
    }
    for (0..4) |i| {
        const off: u32 = @as(u32, @intCast(i)) << 1;
        if (mem.readU16(types.addr.link_recv_read_idx +% off) == mem.readU16(types.addr.link_recv_write_idx +% off)) {
            for (0..4) |j| mem.writeU16(out_words_ptr +% (@as(u32, @intCast(j)) << 1), 0x7FFF);
            return -1;
        }
    }
    for (0..4) |i| {
        const off: u32 = @as(u32, @intCast(i)) << 1;
        const rd_addr = types.addr.link_recv_read_idx +% off;
        const rd = mem.readU16(rd_addr);
        const w = mem.readU16(types.addr.link_recv_ring_buf +% off +% (@as(u32, rd) << 3));
        mem.writeU16(out_words_ptr +% off, w);
        mem.writeU16(rd_addr, (rd +% 1) & 0x3FF);
    }
    return 5;
}
/// Read 4 link frame words from receive rings (`0x08030CE8`).
pub fn readLinkRecvFrameWords() callconv(.c) void {
    if (!abi.enter(0x08030CE8)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @bitCast(readLinkRecvFrameWordsNative(rt.r[0], rt.r[1]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            shared.pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.r[0] = abi.read32(types.addr.link_sio_state_90);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.r[4] = 0x0;
            rt.cpuAdd(&rt.r[6], rt.r[3], 0x2, true);
            rt.r[5] = types.addr.link_recv_write_idx;
            rt.r[2] = types.addr.link_recv_read_idx;
            continue :blk 3;
        },
        2 => {
            abi.fetches(10);
            rt.r[1] = 0x7FFF;
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.write16(rt.r[3], @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            abi.write16(rt.r[3], @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            abi.write16(rt.r[3], @truncate(rt.r[0]));
            abi.write16(rt.r[3] +% 0x2, @truncate(rt.r[0]));
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.r[1] = abi.read16(rt.r[2]);
            rt.r[0] = abi.read16(rt.r[5]);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) continue :blk 5;
            continue :blk 6;
        },
        4 => {
            abi.fetches(2);
            rt.r[0] = 0x5;
            continue :blk 7;
        },
        5 => {
            abi.fetches(12);
            rt.r[1] = 0x7FFF;
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.write16(rt.r[3], @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x0, true);
            abi.write16(rt.r[3], @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            abi.write16(rt.r[3], @truncate(rt.r[0]));
            abi.write16(rt.r[3] +% 0x2, @truncate(rt.r[0]));
            rt.cpuSub(&rt.r[0], 0, 1, true);
            continue :blk 7;
        },
        6 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 3;
            continue :blk 8;
        },
        7 => {
            abi.fetches(6);
            shared.popRegsSeq(&.{ 4, 5, 6 });
            shared.popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        8 => {
            abi.fetches(5);
            rt.r[4] = 0x0;
            rt.r[5] = types.addr.link_recv_ring_buf;
            rt.r[6] = 0x3FF;
            rt.r[2] = types.addr.link_recv_read_idx;
            continue :blk 9;
        },
        9 => {
            abi.fetches(18);
            rt.r[1] = (rt.r[4] << 1) +% (abi.read16(rt.r[2]) << 3) +% rt.r[5];
            abi.write16(rt.r[3], abi.read16(rt.r[1]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], abi.read16(rt.r[2]), 0x1, true);
            abi.write16(rt.r[2], @truncate(rt.r[0]));
            rt.r[0] = rt.r[6] & abi.read16(rt.r[2]);
            abi.write16(rt.r[2], @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 9;
            continue :blk 4;
        },
        else => unreachable,
    }
}

fn spawnWaitProcAndEnterPhase2(comptime ret_addr: u32) void {
    rt.r[0] = types.addr.link_wait_proc_def;
    rt.r[1] = 0;
    _ = shared.callAbiPreservingLr(low_peel_3.func_080131E0, ret_addr);
    mem.writeU16(mem.readU32(types.addr.turn_mode_ptr) +% 4, 2);
}

/// Poll link watchdog, dequeue & dispatch incoming packets (`0x04`/`0x2C`/`0x35..0x3F`/`0x84`/`0x86`), and send local actions (`0x08030DF8`).
pub fn processLinkIncomingPacketsNative() void {
    const tm = mem.readU32(types.addr.turn_mode_ptr);
    if (mem.readU16(tm +% 4) <= 4 or mem.readU8(tm +% 1) == 0) return;

    mem.writeU8(tm +% 0x1A, mem.readU8(tm +% 0x1A) +% 1);
    const tm1 = mem.readU32(types.addr.turn_mode_ptr);
    if (mem.readU16(tm1 +% 4) == 6) {
        if (mem.readU8(tm1 +% 0x1A) > 60) {
            const slot: i8 = @bitCast(mem.readU8(tm1 +% 6));
            mem.writeU8(tm1 +% 0xA +% @as(u32, @bitCast(@as(i32, slot))), 0);
            spawnWaitProcAndEnterPhase2(0x08031345);
            return;
        }
        if (mem.readU8(tm1 +% 1) != 0) {
            const ok = tickLinkConnectionWatchdogNative();
            if (ok == 0) {
                const tm_w = mem.readU32(types.addr.turn_mode_ptr);
                const slot: i8 = @bitCast(mem.readU8(tm_w +% 6));
                mem.writeU8(tm_w +% 0xA +% @as(u32, @bitCast(@as(i32, slot))), 0);
                spawnWaitProcAndEnterPhase2(0x08031345);
                return;
            }
        }
        const tm_chk = mem.readU32(types.addr.turn_mode_ptr);
        if (mem.readU8(tm_chk +% 1) == 2) {
            const rb = mem.readU32(types.addr.link_ring_buf_ptr);
            if (mem.readU8(tm_chk +% 0x1B) > 120 or mem.readU8(rb +% 4) == mem.readU8(rb +% 5)) {
                const slot: i8 = @bitCast(mem.readU8(tm_chk +% 6));
                mem.writeU8(tm_chk +% 0xA +% @as(u32, @bitCast(@as(i32, slot))), 0);
                spawnWaitProcAndEnterPhase2(0x08031345);
                return;
            }
        }
        for (0..4) |p_usize| {
            const p: u32 = @intCast(p_usize);
            if (mem.readU8(tm_chk +% 0x16 +% p) > 60) {
                mem.writeU8(tm_chk +% 0xA +% p, 0);
                spawnWaitProcAndEnterPhase2(0x08031345);
                return;
            }
        }
    }

    const tm2 = mem.readU32(types.addr.turn_mode_ptr);
    const submode = mem.readU8(tm2 +% 1);
    if (submode == 1) {
        const local_slot: i8 = @bitCast(mem.readU8(tm2 +% 6));
        const local_shift: u32 = @as(u32, @bitCast(@as(i32, local_slot))) & 0xFF;
        mem.writeU8(tm2 +% 0x1C, mem.readU8(tm2 +% 0x1C) | @as(u8, @truncate(rt.armLsl(1, local_shift))));

        for (0..4) |p_usize| {
            const p: i8 = @intCast(p_usize);
            while (true) {
                const tm_cur = mem.readU32(types.addr.turn_mode_ptr);
                const pkt = tm_cur +% 0x2C;
                const pkt_len = dequeueLinkRecvPacketNative(p, pkt);
                if (pkt_len <= 0) break;

                if (pkt_len == 0x1A or pkt_len == 0x86) {
                    const tag = mem.readU8(pkt);
                    if (tag == 0x2C) {
                        const name_dst = types.addr.link_lobby_player_names +% (@as(u32, @intCast(p_usize)) *% 13);
                        for (0..13) |b| {
                            mem.writeU8(name_dst +% @as(u32, @intCast(b)), mem.readU8(tm_cur +% 0x32 +% @as(u32, @intCast(b))));
                        }
                        if (!isLinkPlayerConnectedNative(p)) {
                            const tm_h = mem.readU32(types.addr.turn_mode_ptr);
                            if (mem.readU8(tm_h +% 0) == mem.readU8(pkt +% 2) and mem.readU16(tm_h +% 4) <= 5) {
                                if (mem.readU8(tm_h +% 6) == 0) {
                                    mem.writeU8(types.addr.link_pkt_scratch_buf, 0x36);
                                    mem.writeU8(types.addr.link_pkt_scratch_buf +% 1, mem.readU8(tm_h +% 6));
                                    mem.writeU16(types.addr.link_pkt_scratch_buf +% 2, @intCast(p_usize));
                                    _ = enqueueLinkSendPacketNative(types.addr.link_pkt_scratch_buf, 4);
                                }
                                break;
                            }
                        }
                        if (!isLinkPlayerConnectedNative(p)) {
                            const tm_h = mem.readU32(types.addr.turn_mode_ptr);
                            if (mem.readU8(tm_h +% 6) == 0) {
                                const reply_tag: u8 = if (mem.readU8(tm_h +% 0) == mem.readU8(pkt +% 2)) 0x35 else 0x37;
                                mem.writeU8(types.addr.link_pkt_scratch_buf, reply_tag);
                                mem.writeU8(types.addr.link_pkt_scratch_buf +% 1, mem.readU8(tm_h +% 6));
                                mem.writeU16(types.addr.link_pkt_scratch_buf +% 2, @intCast(p_usize));
                                _ = enqueueLinkSendPacketNative(types.addr.link_pkt_scratch_buf, 4);
                            }
                        } else {
                            const tm_h = mem.readU32(types.addr.turn_mode_ptr);
                            if (mem.readU8(tm_h +% 6) == 0) {
                                mem.writeU8(types.addr.link_pkt_scratch_buf, 0x36);
                                mem.writeU8(types.addr.link_pkt_scratch_buf +% 1, mem.readU8(tm_h +% 6));
                                mem.writeU16(types.addr.link_pkt_scratch_buf +% 2, @intCast(p_usize));
                                _ = enqueueLinkSendPacketNative(types.addr.link_pkt_scratch_buf, 4);
                            }
                        }
                    } else if (tag == 0x3F) {
                        const sender = mem.readU8(pkt +% 1);
                        const my_slot: i8 = @bitCast(mem.readU8(tm_cur +% 6));
                        if (@as(i32, sender) != @as(i32, my_slot)) {
                            const seq = mem.readU16(pkt +% 2);
                            const expected = mem.readU16(tm_cur +% 0x24 +% (@as(u32, sender) << 1));
                            if (seq == expected) {
                                turn.cycle.enqueueRemoteActionCommandPacketNative(pkt);
                                const tm_a = mem.readU32(types.addr.turn_mode_ptr);
                                mem.writeU8(types.addr.link_pkt_scratch_buf, 0x3E);
                                mem.writeU8(types.addr.link_pkt_scratch_buf +% 1, mem.readU8(tm_a +% 6));
                                mem.writeU16(types.addr.link_pkt_scratch_buf +% 2, mem.readU16(tm_a +% 0x24 +% (@as(u32, sender) << 1)) +% 1);
                                _ = enqueueLinkSendPacketNative(types.addr.link_pkt_scratch_buf, 4);
                            } else {
                                mem.writeU8(types.addr.link_pkt_scratch_buf, 0x3E);
                                mem.writeU8(types.addr.link_pkt_scratch_buf +% 1, mem.readU8(tm_cur +% 6));
                                mem.writeU16(types.addr.link_pkt_scratch_buf +% 2, expected);
                                _ = enqueueLinkSendPacketNative(types.addr.link_pkt_scratch_buf, 4);
                                continue;
                            }
                        }
                    }
                } else if (pkt_len == 0x84) {
                    if (mem.readU8(pkt) == 0x3B) {
                        mergeLinkArmySaveRecordsNative(@intCast(p_usize), pkt +% 4);
                        const sender = mem.readU8(pkt +% 1);
                        const ack_bit: u8 = @truncate(rt.armLsl(1, sender));
                        mem.writeU8(types.addr.link_player_ack_mask, mem.readU8(types.addr.link_player_ack_mask) | ack_bit);
                    }
                } else if (pkt_len == 4) {
                    const tag = mem.readU8(pkt);
                    if (tag >= 0x35 and tag <= 0x3E) {
                        switch (tag) {
                            0x35 => {
                                const target_s: i8 = @bitCast(mem.readU8(pkt +% 2));
                                if (!isLinkPlayerConnectedNative(target_s)) {
                                    const tm_p = mem.readU32(types.addr.turn_mode_ptr);
                                    mem.writeU8(tm_p +% 0xA +% mem.readU16(pkt +% 2), 2);
                                }
                            },
                            0x36 => {
                                const target = mem.readU16(pkt +% 2);
                                mem.writeU8(tm_cur +% 0xA +% target, 5);
                                mem.writeU8(tm_cur +% 9, mem.readU8(tm_cur +% 9) | @as(u8, @truncate(rt.armLsl(1, target & 0xFF))));
                                mem.writeU8(tm_cur +% 0x16 +% target, 0);
                            },
                            0x37 => {
                                const target_s: i8 = @bitCast(mem.readU8(pkt +% 2));
                                if (!isLinkPlayerConnectedNative(target_s)) {
                                    const tm_p = mem.readU32(types.addr.turn_mode_ptr);
                                    const host_slot = (mem.readU16(tm_p +% 2) & 0x30) >> 4;
                                    mem.writeU8(tm_p +% 0xA +% host_slot, 2);
                                    mem.writeU8(tm_p +% 0xA +% mem.readU16(pkt +% 2), 2);
                                }
                            },
                            0x38 => {
                                mem.writeU16(types.addr.link_send_tail_idx, mem.readU16(types.addr.link_send_head_idx));
                                const sender = mem.readU8(pkt +% 1);
                                mem.writeU8(tm_cur +% 0xA +% sender, 0);
                                mem.writeU8(tm_cur +% 9, mem.readU8(tm_cur +% 9) & ~@as(u8, @truncate(rt.armLsl(1, sender))));
                            },
                            0x39 => {
                                if (mem.readU16(types.addr.turn_phase) == 5) {
                                    rt.r[0] = mem.readU8(pkt +% 1);
                                    _ = shared.callAbiPreservingLr(battle.legacy_wrap.func_08030DC8, 0x080310BB);
                                }
                            },
                            0x3A => {
                                const ready_bit: u8 = @truncate(rt.armLsl(1, @intCast(p_usize)));
                                mem.writeU8(types.addr.link_player_ready_mask, mem.readU8(types.addr.link_player_ready_mask) | ready_bit);
                            },
                            0x3B, 0x3C, 0x3D => {},
                            0x3E => {
                                const sender = mem.readU8(pkt +% 1);
                                const my_slot: i8 = @bitCast(mem.readU8(tm_cur +% 6));
                                if (mem.readU8(types.addr.ai_turn_flag_48c4) != 0 and @as(i32, sender) != @as(i32, my_slot)) {
                                    if (mem.readU16(pkt +% 2) == mem.readU16(tm_cur +% 0x22) +% 1) {
                                        const ack_bit: u8 = @truncate(rt.armLsl(1, @intCast(p_usize)));
                                        mem.writeU8(tm_cur +% 0x1C, mem.readU8(tm_cur +% 0x1C) | ack_bit);
                                    }
                                }
                                if (@as(i32, sender) == @as(i32, my_slot)) continue;
                            },
                            else => unreachable,
                        }
                    }
                }
                break;
            }
        }

        const tm3 = mem.readU32(types.addr.turn_mode_ptr);
        const timer_1d = mem.readU8(tm3 +% 0x1D);
        if (timer_1d == 0) {
            if (mem.readU8(tm3 +% 0x1E) > 60) {
                spawnWaitProcAndEnterPhase2(0x0803121D);
                return;
            }
            rt.r[13] -%= 4;
            const seq_ptr = rt.r[13];
            const out_pkt = turn.cycle.popLocalActionCommandPacketNative(seq_ptr);
            const out_len: u16 = @truncate(mem.readU32(seq_ptr) +% 6);
            rt.r[13] +%= 4;
            if (out_pkt != 0) {
                const sent = enqueueLinkSendPacketNative(out_pkt, out_len);
                const tm4 = mem.readU32(types.addr.turn_mode_ptr);
                mem.writeU8(tm4 +% 0x1D, timer_1d);
                mem.writeU8(tm4 +% 0x1E, mem.readU8(tm4 +% 0x1E) +% 1);
                if (@as(i16, @truncate(sent)) > 0) {
                    mem.writeU8(types.addr.ai_turn_flag_48c4, 1);
                }
            }
        }

        if (mem.readU8(types.addr.ai_turn_flag_48c4) != 0) {
            const tm5 = mem.readU32(types.addr.turn_mode_ptr);
            const conn_mask = mem.readU8(tm5 +% 9);
            if ((mem.readU8(tm5 +% 0x1C) & conn_mask) == conn_mask) {
                mem.writeU16(tm5 +% 0x22, mem.readU16(tm5 +% 0x22) +% 1);
                const tx_head = mem.readU8(tm5 +% 0x1AAC);
                mem.writeU8(tm5 +% (@as(u32, tx_head) *% 0x88) +% 0x12C, 0);
                mem.writeU8(tm5 +% 0x1AAC, (tx_head +% 1) & 0x1F);
                mem.writeU8(types.addr.ai_turn_flag_48c4, 0);
                mem.writeU8(tm5 +% 0x1C, 0);
                mem.writeU8(tm5 +% 0x1E, 0);
                mem.writeU8(tm5 +% 0x1D, 0);
                return;
            }
        }
        const tm6 = mem.readU32(types.addr.turn_mode_ptr);
        mem.writeU8(tm6 +% 0x1D, (mem.readU8(tm6 +% 0x1D) +% 1) & 0xF);
    } else if (submode == 2 or submode == 3) {
        if (mem.readU8(tm2 +% 6) == 0) {
            const rb = mem.readU32(types.addr.link_ring_buf_ptr);
            _ = sendLinkSyncWordNative(rb +% 6, 1);
            mem.writeU16(mem.readU32(types.addr.link_ring_buf_ptr) +% 6, 0x5FFF);
        }
    }
}
/// Poll watchdog and dispatch incoming link packets (`0x08030DF8`).
pub fn processLinkIncomingPackets() callconv(.c) void {
    if (!abi.enter(0x08030DF8)) return;
    if (comptime hal.config.is_native) {
        processLinkIncomingPacketsNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            shared.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            shared.pushRegs(&.{7});
            rt.r[13] -%= 0x4;
            rt.r[7] = types.addr.turn_mode_ptr;
            rt.r[2] = abi.read32(rt.r[7]);
            rt.r[1] = abi.read16(rt.r[2] +% 0x4);
            rt.cpuSub(null, rt.r[1], 0x4, true);
            if (rt.CPU_C and !rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.r[0] = abi.read8(rt.r[2] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 4;
            continue :blk 3;
        },
        2 => {
            continue :blk 5;
        },
        3 => {
            continue :blk 5;
        },
        4 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], abi.read8(rt.r[2] +% 0x1A), 0x1, true);
            abi.write8(rt.r[2] +% 0x1A, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[7]);
            rt.r[0] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if (!rt.CPU_Z) continue :blk 7;
            continue :blk 6;
        },
        5 => {
            abi.fetches(12);
            rt.r[13] +%= 0x4;
            shared.popRegsSeq(&.{3});
            rt.r[8] = rt.r[3];
            shared.popRegsSeq(&.{ 4, 5, 6, 7 });
            shared.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        6 => {
            abi.fetches(4);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1A);
            rt.cpuSub(null, rt.r[0], 0x3C, true);
            if (!rt.CPU_C or rt.CPU_Z) continue :blk 9;
            continue :blk 8;
        },
        7 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[7]);
            rt.cpuAdd(&rt.r[2], abi.read8(rt.r[1] +% 0x1), 0x0, true);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if (rt.CPU_Z) continue :blk 11;
            continue :blk 10;
        },
        8 => {
            abi.fetches(3);
            rt.r[0] = @bitCast(abi.signExtend8(abi.read8(rt.r[1] +% 0x6)));
            continue :blk 12;
        },
        9 => {
            abi.fetches(4);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 14;
            continue :blk 13;
        },
        10 => {
            continue :blk 15;
        },
        11 => {
            abi.fetches(10);
            rt.r[0] = @bitCast(abi.signExtend8(abi.read8(rt.r[1] +% 0x6)));
            rt.r[2] = rt.armLsl(rt.r[2], rt.r[0] & 0xFF);
            rt.r[2] = rt.r[2] | abi.read8(rt.r[1] +% 0x1C);
            abi.write8(rt.r[1] +% 0x1C, @truncate(rt.r[2]));
            rt.r[6] = 0x0;
            continue :blk 16;
        },
        12 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xA, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = 0x0;
            abi.write8(rt.r[1], 0);
            continue :blk 17;
        },
        13 => {
            abi.fetches(2);
            if (!abi.call(tickLinkConnectionWatchdog, 0x08030E43)) return;
            continue :blk 18;
        },
        14 => {
            abi.fetches(8);
            rt.r[7] = types.addr.turn_mode_ptr;
            rt.r[2] = abi.read32(rt.r[7]);
            rt.r[1] = abi.read8(rt.r[2] +% 0x1);
            rt.cpuSub(null, rt.r[1], 0x2, true);
            if (!rt.CPU_Z) continue :blk 20;
            continue :blk 19;
        },
        15 => {
            abi.fetches(4);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) continue :blk 22;
            continue :blk 21;
        },
        16 => {
            abi.fetches(9);
            rt.r[4] = rt.r[6] << 24;
            rt.r[0] = rt.asrConst(rt.r[4], 24);
            rt.r[5] = types.addr.turn_mode_ptr;
            rt.cpuAdd(&rt.r[1], abi.read32(rt.r[5]), 0x2C, true);
            if (!abi.call(dequeueLinkRecvPacket, 0x08030EDF)) return;
            continue :blk 23;
        },
        17 => {
            abi.fetches(5);
            rt.r[0] = types.addr.link_wait_proc_def;
            rt.r[1] = 0x0;
            if (!abi.call(low_peel_3.func_080131E0, 0x08031345)) return;
            continue :blk 24;
        },
        18 => {
            abi.fetches(4);
            rt.r[0] = rt.r[0] << 24;
            rt.r[2] = rt.r[0] >> 24;
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) continue :blk 14;
            continue :blk 25;
        },
        19 => {
            abi.fetches(4);
            rt.r[0] = abi.read8(rt.r[2] +% 0x1B);
            rt.cpuSub(null, rt.r[0], 0x78, true);
            if (rt.CPU_C and !rt.CPU_Z) continue :blk 27;
            continue :blk 26;
        },
        20 => {
            abi.fetches(6);
            rt.r[6] = 0x0;
            rt.r[2] = abi.read32(types.addr.turn_mode_ptr);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x16, true);
            continue :blk 28;
        },
        21 => {
            abi.fetches(4);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (!rt.CPU_Z) continue :blk 5;
            continue :blk 22;
        },
        22 => {
            abi.fetches(4);
            rt.r[0] = abi.read8(rt.r[1] +% 0x6);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 5;
            continue :blk 29;
        },
        23 => {
            abi.fetches(6);
            rt.r[0] = @bitCast(abi.signExtend16(@truncate(rt.r[0])));
            rt.cpuAdd(&rt.r[7], rt.r[6], 0x1, true);
            rt.r[8] = rt.r[4];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z and rt.CPU_N == rt.CPU_V) continue :blk 31;
            continue :blk 30;
        },
        24 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(types.addr.turn_mode_ptr);
            continue :blk 32;
        },
        25 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[7]);
            rt.r[1] = @bitCast(abi.signExtend8(abi.read8(rt.r[0] +% 0x6)));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write8(rt.r[0], @truncate(rt.r[2]));
            continue :blk 17;
        },
        26 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(types.addr.link_ring_buf_ptr);
            rt.r[1] = abi.read8(rt.r[0] +% 0x4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x5);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) continue :blk 20;
            continue :blk 27;
        },
        27 => {
            abi.fetches(4);
            rt.r[0] = @bitCast(abi.signExtend8(abi.read8(rt.r[2] +% 0x6)));
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            continue :blk 12;
        },
        28 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[1] +% rt.r[6]);
            rt.cpuSub(null, rt.r[0], 0x3C, true);
            if (!rt.CPU_C or rt.CPU_Z) continue :blk 34;
            continue :blk 33;
        },
        29 => {
            abi.fetches(6);
            rt.r[4] = types.addr.link_ring_buf_ptr;
            rt.cpuAdd(&rt.r[0], abi.read32(rt.r[4]), 0x6, true);
            rt.r[1] = 0x1;
            if (!abi.call(sendLinkSyncWord, 0x0803131F)) return;
            continue :blk 35;
        },
        30 => {
            continue :blk 36;
        },
        31 => {
            abi.fetches(3);
            rt.cpuSub(null, rt.r[0], 0x1A, true);
            if (rt.CPU_Z) continue :blk 38;
            continue :blk 37;
        },
        32 => {
            abi.fetches(5);
            rt.r[0] = 0x2;
            abi.write16(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            continue :blk 5;
        },
        33 => {
            continue :blk 39;
        },
        34 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 28;
            continue :blk 7;
        },
        35 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[4]);
            abi.write16(rt.r[1] +% 0x6, 0x5FFF);
            continue :blk 5;
        },
        36 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[6], rt.r[7], 0x0, true);
            rt.cpuSub(null, rt.r[6], 0x3, true);
            if (!rt.CPU_Z and rt.CPU_N == rt.CPU_V) continue :blk 41;
            continue :blk 40;
        },
        37 => {
            abi.fetches(3);
            rt.cpuSub(null, rt.r[0], 0x1A, true);
            if (!rt.CPU_Z and rt.CPU_N == rt.CPU_V) continue :blk 43;
            continue :blk 42;
        },
        38 => {
            abi.fetches(7);
            rt.r[5] = types.addr.turn_mode_ptr;
            rt.r[2] = abi.read32(rt.r[5]);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x2C, true);
            rt.r[0] = abi.read8(rt.r[4]);
            rt.cpuSub(null, rt.r[0], 0x2C, true);
            if (rt.CPU_Z) continue :blk 45;
            continue :blk 44;
        },
        39 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0xA, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[1] = 0x0;
            abi.write8(rt.r[0], 0);
            continue :blk 17;
        },
        40 => {
            continue :blk 16;
        },
        41 => {
            abi.fetches(8);
            rt.r[1] = types.addr.turn_mode_ptr;
            rt.r[2] = abi.read32(rt.r[1]);
            rt.r[5] = abi.read8(rt.r[2] +% 0x1D);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (!rt.CPU_Z) continue :blk 47;
            continue :blk 46;
        },
        42 => {
            abi.fetches(3);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (!rt.CPU_Z) continue :blk 49;
            continue :blk 48;
        },
        43 => {
            abi.fetches(3);
            rt.cpuSub(null, rt.r[0], 0x84, true);
            if (!rt.CPU_Z) continue :blk 51;
            continue :blk 50;
        },
        44 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[7], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x3F, true);
            if (rt.CPU_Z) continue :blk 53;
            continue :blk 52;
        },
        45 => {
            abi.fetches(8);
            rt.r[3] = 0x0;
            rt.cpuAdd(&rt.r[7], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x32, true);
            rt.cpuAdd(&rt.r[2], rt.r[6] *% 0xD, types.addr.link_lobby_player_names, true);
            continue :blk 54;
        },
        46 => {
            abi.fetches(4);
            rt.r[0] = abi.read8(rt.r[2] +% 0x1E);
            rt.cpuSub(null, rt.r[0], 0x3C, true);
            if (!rt.CPU_C or rt.CPU_Z) continue :blk 56;
            continue :blk 55;
        },
        47 => {
            abi.fetches(6);
            rt.r[5] = types.addr.ai_turn_flag_48c4;
            rt.r[0] = abi.read8(rt.r[5]);
            rt.r[7] = types.addr.turn_mode_ptr;
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 58;
            continue :blk 57;
        },
        48 => {
            continue :blk 59;
        },
        49 => {
            continue :blk 36;
        },
        50 => {
            continue :blk 60;
        },
        51 => {
            abi.fetches(3);
            rt.cpuSub(null, rt.r[0], 0x86, true);
            if (rt.CPU_Z) continue :blk 38;
            continue :blk 61;
        },
        52 => {
            continue :blk 36;
        },
        53 => {
            abi.fetches(6);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1);
            rt.r[0] = @bitCast(abi.signExtend8(abi.read8(rt.r[2] +% 0x6)));
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) continue :blk 63;
            continue :blk 62;
        },
        54 => {
            abi.fetches(8);
            abi.write8(rt.r[2], abi.read8(rt.r[5] +% rt.r[3]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            continue :blk 64;
        },
        55 => {
            abi.fetches(5);
            rt.r[0] = types.addr.link_wait_proc_def;
            rt.r[1] = 0x0;
            if (!abi.call(low_peel_3.func_080131E0, 0x0803121D)) return;
            continue :blk 65;
        },
        56 => {
            abi.fetches(4);
            rt.r[0] = rt.r[13];
            if (!abi.call(turn.cycle.popLocalActionCommandPacket, 0x0803122F)) return;
            continue :blk 66;
        },
        57 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(rt.r[7]);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1C);
            rt.r[1] = abi.read8(rt.r[4] +% 0x9);
            rt.r[2] = rt.r[1];
            rt.r[0] = rt.r[0] & rt.r[1];
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if (!rt.CPU_Z) continue :blk 58;
            continue :blk 67;
        },
        58 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(rt.r[7]);
            rt.cpuAdd(&rt.r[0], abi.read8(rt.r[1] +% 0x1D), 0x1, true);
            abi.write8(rt.r[1] +% 0x1D, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[7]);
            rt.r[0] = 0xF & abi.read8(rt.r[1] +% 0x1D);
            abi.write8(rt.r[1] +% 0x1D, @truncate(rt.r[0]));
            continue :blk 5;
        },
        59 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[5], abi.read32(rt.r[5]), 0x2C, true);
            rt.r[0] = abi.read8(rt.r[5]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x35, true);
            rt.cpuSub(null, rt.r[0], 0x9, true);
            if (!rt.CPU_C or rt.CPU_Z) continue :blk 69;
            continue :blk 68;
        },
        60 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[5]);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x2C, true);
            rt.r[2] = abi.read8(rt.r[4]);
            rt.cpuSub(null, rt.r[2], 0x3B, true);
            if (rt.CPU_Z) continue :blk 71;
            continue :blk 70;
        },
        61 => {
            continue :blk 36;
        },
        62 => {
            continue :blk 36;
        },
        63 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[2], 0x24, true);
            rt.r[0] = abi.read16(rt.r[3] +% (rt.r[1] << 1));
            rt.r[1] = abi.read16(rt.r[4] +% 0x2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) continue :blk 73;
            continue :blk 72;
        },
        64 => {
            abi.fetches(3);
            rt.cpuSub(null, rt.r[3], 0xC, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 54;
            continue :blk 74;
        },
        65 => {
            abi.fetches(3);
            rt.r[1] = abi.read32(rt.r[7]);
            continue :blk 32;
        },
        66 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) continue :blk 47;
            continue :blk 75;
        },
        67 => {
            abi.fetches(30);
            rt.cpuAdd(&rt.r[0], abi.read16(rt.r[4] +% 0x22), 0x1, true);
            rt.r[3] = 0x0;
            abi.write16(rt.r[4] +% 0x22, @truncate(rt.r[0]));
            rt.r[2] = 0x1AAC;
            rt.r[1] = abi.read8(rt.r[4] +% rt.r[2]);
            rt.r[0] = ((rt.r[1] << 4) +% rt.r[1]) << 3;
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x96 << 1, true);
            abi.write8(rt.r[0], 0);
            rt.r[1] = abi.read32(rt.r[7]) +% rt.r[2];
            rt.cpuAdd(&rt.r[0], abi.read8(rt.r[1]), 0x1, true);
            abi.write8(rt.r[1], @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[7]) +% rt.r[2];
            rt.r[0] = 0x1F & abi.read8(rt.r[1]);
            abi.write8(rt.r[1], @truncate(rt.r[0]));
            abi.write8(rt.r[5], 0);
            rt.r[0] = abi.read32(rt.r[7]);
            abi.write8(rt.r[0] +% 0x1C, 0);
            abi.write8(rt.r[0] +% 0x1E, 0);
            abi.write8(rt.r[0] +% 0x1D, 0);
            continue :blk 5;
        },
        68 => {
            continue :blk 36;
        },
        69 => {
            abi.fetches(6);
            rt.r[0] = abi.read32((rt.r[0] << 2) +% 0x08031080);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0803119C => continue :blk 81,
                0x080311C8 => continue :blk 82,
                0x08031160 => continue :blk 80,
                0x08031128 => continue :blk 79,
                0x080310A8 => continue :blk 76,
                0x08031114 => continue :blk 78,
                0x080311F8 => continue :blk 36,
                0x080310C0 => continue :blk 77,
                else => unreachable,
            }
        },
        70 => {
            continue :blk 36;
        },
        71 => {
            abi.fetches(5);
            rt.r[0] = @bitCast(abi.signExtend16(@truncate(rt.r[6])));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x30, true);
            if (!abi.call(mergeLinkArmySaveRecords, 0x0803104D)) return;
            continue :blk 83;
        },
        72 => {
            abi.fetches(12);
            rt.r[0] = types.addr.link_pkt_scratch_buf;
            abi.write8(rt.r[0], 0x3E);
            abi.write8(rt.r[0] +% 0x1, abi.read8(rt.r[2] +% 0x6));
            rt.r[4] = abi.read8(rt.r[4] +% 0x1);
            rt.r[1] = abi.read16(rt.r[3] +% (rt.r[4] << 1));
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[1]));
            rt.r[1] = 0x4;
            if (!abi.call(enqueueLinkSendPacket, 0x08030F5B)) return;
            continue :blk 84;
        },
        73 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(turn.cycle.enqueueRemoteActionCommandPacket, 0x08030F6B)) return;
            continue :blk 85;
        },
        74 => {
            abi.fetches(4);
            rt.r[0] = rt.asrConst(rt.r[8], 24);
            if (!abi.call(isLinkPlayerConnected, 0x08030FB5)) return;
            continue :blk 86;
        },
        75 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], abi.read32(rt.r[13]), 0x6, true);
            rt.r[1] = @as(u16, @truncate(rt.r[1]));
            if (!abi.call(enqueueLinkSendPacket, 0x08031241)) return;
            continue :blk 87;
        },
        76 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[7], rt.r[6], 0x1, true);
            rt.r[0] = abi.read16(types.addr.turn_phase);
            rt.cpuSub(null, rt.r[0], 0x5, true);
            continue :blk 88;
        },
        77 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(types.addr.ai_turn_flag_48c4);
            rt.r[1] = abi.read8(rt.r[5] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 90;
            continue :blk 89;
        },
        78 => {
            abi.fetches(6);
            rt.r[0] = types.addr.link_player_ready_mask;
            rt.r[1] = rt.armLsl(0x1, rt.r[6] & 0xFF) | abi.read8(rt.r[0]);
            abi.write8(rt.r[0], @truncate(rt.r[1]));
            continue :blk 91;
        },
        79 => {
            abi.fetches(18);
            rt.r[0] = abi.read16(types.addr.link_send_head_idx);
            abi.write16(types.addr.link_send_tail_idx, @truncate(rt.r[0]));
            rt.r[2] = types.addr.turn_mode_ptr;
            rt.r[0] = abi.read32(rt.r[2]) +% 0xA +% abi.read8(rt.r[5] +% 0x1);
            abi.write8(rt.r[0], 0);
            rt.r[2] = abi.read32(rt.r[2]);
            rt.r[5] = abi.read8(rt.r[5] +% 0x1);
            rt.r[0] = rt.armLsl(0x1, rt.r[5] & 0xFF);
            rt.r[1] = abi.read8(rt.r[2] +% 0x9) & ~rt.r[0];
            abi.write8(rt.r[2] +% 0x9, @truncate(rt.r[1]));
            continue :blk 91;
        },
        80 => {
            abi.fetches(4);
            rt.r[0] = @bitCast(abi.signExtend8(abi.read8(rt.r[5] +% 0x2)));
            if (!abi.call(isLinkPlayerConnected, 0x08031169)) return;
            continue :blk 92;
        },
        81 => {
            abi.fetches(4);
            rt.r[0] = @bitCast(abi.signExtend8(abi.read8(rt.r[5] +% 0x2)));
            if (!abi.call(isLinkPlayerConnected, 0x080311A5)) return;
            continue :blk 93;
        },
        82 => {
            abi.fetches(18);
            rt.r[3] = types.addr.turn_mode_ptr;
            rt.r[1] = abi.read32(rt.r[3]) +% 0xA +% abi.read16(rt.r[5] +% 0x2);
            rt.r[4] = 0x0;
            abi.write8(rt.r[1], 0x5);
            rt.r[2] = abi.read32(rt.r[3]);
            rt.r[0] = abi.read16(rt.r[5] +% 0x2);
            rt.r[1] = rt.armLsl(0x1, rt.r[0] & 0xFF) | abi.read8(rt.r[2] +% 0x9);
            abi.write8(rt.r[2] +% 0x9, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[3]) +% 0x16 +% abi.read16(rt.r[5] +% 0x2);
            abi.write8(rt.r[0], 0);
            continue :blk 91;
        },
        83 => {
            abi.fetches(8);
            rt.r[2] = types.addr.link_player_ack_mask;
            rt.r[4] = abi.read8(rt.r[4] +% 0x1);
            rt.r[0] = rt.armLsl(0x1, rt.r[4] & 0xFF) | abi.read8(rt.r[2]);
            abi.write8(rt.r[2], @truncate(rt.r[0]));
            continue :blk 36;
        },
        84 => {
            continue :blk 16;
        },
        85 => {
            abi.fetches(11);
            rt.r[0] = types.addr.link_pkt_scratch_buf;
            abi.write8(rt.r[0], 0x3E);
            rt.r[2] = abi.read32(rt.r[5]);
            abi.write8(rt.r[0] +% 0x1, abi.read8(rt.r[2] +% 0x6));
            rt.r[4] = abi.read8(rt.r[4] +% 0x1);
            rt.cpuAdd(&rt.r[1], abi.read16(rt.r[2] +% 0x24 +% (rt.r[4] << 1)), 0x1, true);
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[1]));
            continue :blk 94;
        },
        86 => {
            abi.fetches(4);
            rt.r[0] = rt.r[0] << 24;
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 96;
            continue :blk 95;
        },
        87 => {
            abi.fetches(4);
            rt.r[0] = rt.r[0] << 16;
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 98;
            continue :blk 97;
        },
        88 => {
            abi.fetches(2);
            if (rt.CPU_Z) continue :blk 100;
            continue :blk 99;
        },
        89 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(types.addr.turn_mode_ptr);
            rt.r[0] = @bitCast(abi.signExtend8(abi.read8(rt.r[2] +% 0x6)));
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) continue :blk 90;
            continue :blk 101;
        },
        90 => {
            abi.fetches(6);
            rt.r[0] = @bitCast(abi.signExtend8(abi.read8(abi.read32(types.addr.turn_mode_ptr) +% 0x6)));
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) continue :blk 103;
            continue :blk 102;
        },
        91 => {
            abi.fetches(2);
            rt.cpuAdd(&rt.r[7], rt.r[6], 0x1, true);
            continue :blk 36;
        },
        92 => {
            abi.fetches(4);
            rt.r[0] = rt.r[0] << 24;
            rt.cpuAdd(&rt.r[7], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 36;
            continue :blk 104;
        },
        93 => {
            abi.fetches(4);
            rt.r[0] = rt.r[0] << 24;
            rt.cpuAdd(&rt.r[7], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 36;
            continue :blk 105;
        },
        94 => {
            abi.fetches(3);
            rt.r[1] = 0x4;
            if (!abi.call(enqueueLinkSendPacket, 0x08031029)) return;
            continue :blk 106;
        },
        95 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(types.addr.turn_mode_ptr);
            rt.r[0] = abi.read8(rt.r[1]);
            rt.r[2] = abi.read8(rt.r[4] +% 0x2);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if (!rt.CPU_Z) continue :blk 96;
            continue :blk 107;
        },
        96 => {
            abi.fetches(4);
            rt.r[0] = rt.asrConst(rt.r[8], 24);
            if (!abi.call(isLinkPlayerConnected, 0x08030FD5)) return;
            continue :blk 108;
        },
        97 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[7]);
            abi.write8(rt.r[0] +% 0x1D, @truncate(rt.r[5]));
            rt.r[1] = abi.read32(rt.r[7]);
            rt.cpuAdd(&rt.r[0], abi.read8(rt.r[1] +% 0x1E), 0x1, true);
            abi.write8(rt.r[1] +% 0x1E, @truncate(rt.r[0]));
            abi.write8(types.addr.ai_turn_flag_48c4, 0x1);
            continue :blk 47;
        },
        98 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[7]);
            abi.write8(rt.r[0] +% 0x1D, @truncate(rt.r[5]));
            rt.r[1] = abi.read32(rt.r[7]);
            rt.cpuAdd(&rt.r[0], abi.read8(rt.r[1] +% 0x1E), 0x1, true);
            abi.write8(rt.r[1] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 47;
        },
        99 => {
            continue :blk 36;
        },
        100 => {
            abi.fetches(3);
            rt.r[0] = abi.read8(rt.r[5] +% 0x1);
            if (!abi.call(battle.legacy_wrap.func_08030DC8, 0x080310BB)) return;
            continue :blk 109;
        },
        101 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], abi.read16(rt.r[2] +% 0x22), 0x1, true);
            rt.r[0] = @as(u16, @truncate(rt.r[0]));
            rt.r[5] = abi.read16(rt.r[5] +% 0x2);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (!rt.CPU_Z) continue :blk 90;
            continue :blk 110;
        },
        102 => {
            continue :blk 16;
        },
        103 => {
            continue :blk 91;
        },
        104 => {
            abi.fetches(17);
            rt.r[3] = types.addr.turn_mode_ptr;
            rt.r[1] = abi.read32(rt.r[3]);
            rt.r[0] = (0x30 & abi.read16(rt.r[1] +% 0x2)) >> 4;
            rt.r[2] = 0x2;
            abi.write8(rt.r[1] +% 0xA +% rt.r[0], 0x2);
            rt.r[0] = abi.read32(rt.r[3]) +% 0xA +% abi.read16(rt.r[5] +% 0x2);
            abi.write8(rt.r[0], 0x2);
            rt.r[0] = abi.read16(abi.read32(rt.r[3]) +% 0x4);
            continue :blk 36;
        },
        105 => {
            abi.fetches(10);
            rt.r[2] = types.addr.turn_mode_ptr;
            rt.r[0] = abi.read32(rt.r[2]) +% 0xA +% abi.read16(rt.r[5] +% 0x2);
            abi.write8(rt.r[0], 0x2);
            rt.r[0] = abi.read16(abi.read32(rt.r[2]) +% 0x4);
            continue :blk 36;
        },
        106 => {
            continue :blk 36;
        },
        107 => {
            abi.fetches(4);
            rt.r[0] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if (!rt.CPU_C or rt.CPU_Z) continue :blk 111;
            continue :blk 96;
        },
        108 => {
            abi.fetches(4);
            rt.r[0] = @as(u8, @truncate(rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) continue :blk 112;
            continue :blk 111;
        },
        109 => {
            continue :blk 36;
        },
        110 => {
            abi.fetches(7);
            rt.r[0] = rt.armLsl(0x1, rt.r[6] & 0xFF) | abi.read8(rt.r[2] +% 0x1C);
            abi.write8(rt.r[2] +% 0x1C, @truncate(rt.r[0]));
            continue :blk 91;
        },
        111 => {
            abi.fetches(5);
            rt.r[2] = abi.read32(types.addr.turn_mode_ptr);
            rt.r[0] = abi.read8(rt.r[2] +% 0x6);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 114;
            continue :blk 113;
        },
        112 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(types.addr.turn_mode_ptr);
            rt.r[0] = abi.read8(rt.r[1] +% 0x6);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 116;
            continue :blk 115;
        },
        113 => {
            continue :blk 36;
        },
        114 => {
            abi.fetches(5);
            rt.r[0] = types.addr.link_pkt_scratch_buf;
            abi.write8(rt.r[0], 0x36);
            rt.r[1] = abi.read8(rt.r[2] +% 0x6);
            continue :blk 117;
        },
        115 => {
            continue :blk 36;
        },
        116 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[1]);
            rt.r[2] = 0x35;
            rt.r[4] = abi.read8(rt.r[4] +% 0x2);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (rt.CPU_Z) continue :blk 119;
            continue :blk 118;
        },
        117 => {
            abi.fetches(4);
            abi.write8(rt.r[0] +% 0x1, @truncate(rt.r[1]));
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[6]));
            continue :blk 94;
        },
        118 => {
            abi.fetches(2);
            rt.r[2] = 0x37;
            continue :blk 119;
        },
        119 => {
            abi.fetches(4);
            rt.r[0] = types.addr.link_pkt_scratch_buf;
            abi.write8(rt.r[0], @truncate(rt.r[2]));
            rt.r[1] = abi.read8(rt.r[1] +% 0x6);
            continue :blk 117;
        },
        else => unreachable,
    }
}

/// Merge incoming save bitmasks and 3x32-byte army/CO records from `pkt_ptr` into `link_merged_save_buf` (`0x08031364`).
pub fn mergeLinkArmySaveRecordsNative(slot: u16, pkt_ptr: u32) void {
    const dst_base = types.addr.link_merged_save_buf;
    for (0..3) |i_usize| {
        const i: u32 = @intCast(i_usize);
        mem.writeU8(dst_base +% i, mem.readU8(dst_base +% i) | mem.readU8(pkt_ptr +% i));
    }
    for (0..3) |i_usize| {
        const i: u32 = @intCast(i_usize);
        mem.writeU8(dst_base +% 3 +% i, mem.readU8(dst_base +% 3 +% i) | mem.readU8(pkt_ptr +% 3 +% i));
    }
    for (0..23) |i_usize| {
        const i: u32 = @intCast(i_usize);
        mem.writeU8(dst_base +% 6 +% i, mem.readU8(dst_base +% 6 +% i) | mem.readU8(pkt_ptr +% 6 +% i));
    }

    const slot_base: u32 = @as(u32, slot) *% 3;
    for (0..3) |entry_usize| {
        const entry: u32 = @intCast(entry_usize);
        const dst_off = (slot_base +% entry) << 5;
        const src_off = entry << 5;
        const dst_rec = dst_base +% dst_off;
        const src_rec = pkt_ptr +% src_off;
        mem.writeU16(dst_rec +% 0x20, mem.readU16(src_rec +% 0x20));
        mem.writeU16(dst_rec +% 0x22, mem.readU16(src_rec +% 0x22));
        mem.writeU8(dst_rec +% 0x35, mem.readU8(src_rec +% 0x35));
        mem.writeU8(dst_rec +% 0x3B, mem.readU8(src_rec +% 0x3B));
        mem.writeU8(dst_rec +% 0x3C, mem.readU8(src_rec +% 0x3C));
        for (0..17) |b_usize| {
            const b: u32 = @intCast(b_usize);
            mem.writeU8(dst_rec +% 0x24 +% b, mem.readU8(src_rec +% 0x24 +% b));
        }
        for (0..5) |b_usize| {
            const b: u32 = @intCast(b_usize);
            mem.writeU8(dst_rec +% 0x36 +% b, mem.readU8(src_rec +% 0x36 +% b));
        }
    }
}
/// Merge link army save flags and records (`0x08031364`).
pub fn mergeLinkArmySaveRecords() callconv(.c) void {
    if (!abi.enter(0x08031364)) return;
    if (comptime hal.config.is_native) {
        mergeLinkArmySaveRecordsNative(@truncate(rt.r[0]), rt.r[1]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            shared.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            shared.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x8;
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.r[5] = @as(u16, @truncate(rt.r[0]));
            rt.r[4] = 0x0;
            rt.r[3] = types.addr.link_merged_save_buf;
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[2], rt.r[4], rt.r[3], true);
            rt.r[1] = abi.read8(rt.r[2]) | abi.read8(rt.r[7] +% rt.r[4]);
            abi.write8(rt.r[2], @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x2, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 1;
            continue :blk 2;
        },
        2 => {
            abi.fetches(11);
            rt.r[4] = 0x0;
            rt.cpuAdd(&rt.r[6], rt.r[7], 0x6, true);
            rt.r[8] = rt.r[5] << 16;
            rt.r[12] = 0x24 +% rt.r[7];
            abi.write32(rt.r[13] +% 0x4, rt.r[7] +% 0x36);
            rt.r[5] = types.addr.link_merged_save_buf +% 3;
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x3, true);
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[2], rt.r[4], rt.r[5], true);
            rt.r[1] = abi.read8(rt.r[2]) | abi.read8(rt.r[3] +% rt.r[4]);
            abi.write8(rt.r[2], @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x2, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 3;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            rt.r[4] = 0x0;
            rt.r[5] = types.addr.link_merged_save_buf +% 6;
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x0, true);
            continue :blk 5;
        },
        5 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[2], rt.r[4], rt.r[5], true);
            rt.r[1] = abi.read8(rt.r[2]) | abi.read8(rt.r[3] +% rt.r[4]);
            abi.write8(rt.r[2], @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x16, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 5;
            continue :blk 6;
        },
        6 => {
            abi.fetches(10);
            rt.r[5] = 0x0;
            rt.r[9] = types.addr.link_merged_save_buf;
            rt.r[0] = rt.asrConst(rt.r[8], 16);
            rt.cpuAdd(&rt.r[1], rt.r[0] << 1, rt.r[0], true);
            abi.write32(rt.r[13], rt.r[1]);
            rt.r[10] = rt.r[12];
            rt.r[8] = rt.r[0];
            continue :blk 7;
        },
        7 => {
            abi.fetches(29);
            rt.r[2] = (abi.read32(rt.r[13]) +% rt.r[5]) << 5;
            rt.r[4] = rt.r[2] +% rt.r[9];
            rt.r[3] = rt.r[5] << 5;
            rt.r[12] = rt.r[7] +% rt.r[3];
            abi.write16(rt.r[4] +% 0x20, abi.read16(rt.r[12] +% 0x20));
            abi.write16(rt.r[4] +% 0x22, abi.read16(rt.r[12] +% 0x22));
            abi.write8(rt.r[4] +% 0x35, abi.read8(rt.r[12] +% 0x35));
            abi.write8(rt.r[4] +% 0x3B, abi.read8(rt.r[12] +% 0x3B));
            abi.write8(rt.r[4] +% 0x3C, abi.read8(rt.r[12] +% 0x3C));
            rt.r[4] = 0x0;
            rt.cpuAdd(&rt.r[6], rt.r[5], 0x1, true);
            rt.r[2] = rt.r[2] +% (rt.r[9] +% 0x24);
            rt.r[1] = rt.r[3] +% rt.r[10];
            continue :blk 8;
        },
        8 => {
            abi.fetches(7);
            abi.write8(rt.r[2], abi.read8(rt.r[1]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x10, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 8;
            continue :blk 9;
        },
        9 => {
            abi.fetches(10);
            rt.r[4] = 0x0;
            rt.r[0] = (((rt.r[8] << 1) +% rt.r[8]) +% rt.r[5]) << 5;
            rt.cpuAdd(&rt.r[1], rt.r[0], types.addr.link_merged_save_buf +% 0x36, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], abi.read32(rt.r[13] +% 0x4), true);
            continue :blk 10;
        },
        10 => {
            abi.fetches(7);
            abi.write8(rt.r[1], abi.read8(rt.r[3]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x4, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 10;
            continue :blk 11;
        },
        11 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[5], rt.r[6], 0x0, true);
            rt.cpuSub(null, rt.r[5], 0x2, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 7;
            continue :blk 12;
        },
        12 => {
            abi.fetches(12);
            rt.r[13] +%= 0x8;
            shared.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            shared.popRegsSeq(&.{ 4, 5, 6, 7 });
            shared.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Reset link input sync ring buffers and frame parity (`0x08031488`).
pub fn resetLinkInputSyncBuffersNative() void {
    const rb = mem.readU32(types.addr.link_ring_buf_ptr);
    mem.writeU16(rb, (mem.readU16(rb) +% 1) & 7);
    _ = shared.callAbiPreservingLr(clusters_low_2.func_0801114C, 0x080314A7);
    mem.writeU16(types.addr.reg_ime, 0);
    for (0..4) |i| {
        const rb2 = mem.readU32(types.addr.link_ring_buf_ptr);
        const cell = rb2 +% 8 +% (@as(u32, @intCast(i)) << 1);
        mem.writeU16(cell, mem.readU16(cell) | 0xFFFF);
    }
    const rb3 = mem.readU32(types.addr.link_ring_buf_ptr);
    mem.writeU16(rb3 +% 6, 0x5FFF);
    mem.writeU8(rb3 +% 5, 0);
    mem.writeU8(rb3 +% 4, 1);
    mem.writeU16(types.addr.reg_ime, 1);
}
/// Reset link input sync buffers (`0x08031488`).
pub fn resetLinkInputSyncBuffers() callconv(.c) void {
    if (!abi.enter(0x08031488)) return;
    if (comptime hal.config.is_native) {
        resetLinkInputSyncBuffersNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            shared.pushRegs(&.{ 4, 5, 14 });
            rt.r[5] = types.addr.link_ring_buf_ptr;
            rt.r[1] = abi.read32(rt.r[5]);
            rt.cpuAdd(&rt.r[0], abi.read16(rt.r[1]), 0x1, true);
            rt.r[4] = 0x0;
            abi.write16(rt.r[1], @truncate(rt.r[0]));
            rt.r[0] = 0x7 & abi.read16(rt.r[1]);
            abi.write16(rt.r[1], @truncate(rt.r[0]));
            if (!abi.call(clusters_low_2.func_0801114C, 0x080314A7)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.write16(types.addr.reg_ime, 0);
            rt.r[2] = 0x0;
            rt.r[3] = 0xFFFF;
            rt.cpuAdd(&rt.r[4], rt.r[5], 0x0, true);
            continue :blk 2;
        },
        2 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[5]) +% 0x8 +% (rt.r[2] << 1);
            rt.r[1] = abi.read16(rt.r[0]) | rt.r[3];
            abi.write16(rt.r[0], @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 2;
            continue :blk 3;
        },
        3 => {
            abi.fetches(17);
            rt.r[1] = abi.read32(rt.r[4]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write16(rt.r[1] +% 0x6, 0x5FFF);
            abi.write8(rt.r[1] +% 0x5, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(rt.r[4]);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write8(rt.r[0] +% 0x4, @truncate(rt.r[1]));
            abi.write16(types.addr.reg_ime, @truncate(rt.r[1]));
            shared.popRegsSeq(&.{ 4, 5 });
            shared.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Copy 4 player input words from `link_ring_buf[+8]` ring to `link_ring_buf[+0x208]` and advance read cursor (`0x080314F8`).
pub fn pushLinkInputFrameNative() void {
    const rb = mem.readU32(types.addr.link_ring_buf_ptr);
    const rd = mem.readU8(rb +% 5);
    for (0..4) |i| {
        const off: u32 = @as(u32, @intCast(i)) << 1;
        const val = mem.readU16(rb +% 8 +% (@as(u32, rd) << 3) +% off);
        mem.writeU16(rb +% 0x208 +% off, val);
    }
    mem.writeU8(rb +% 5, (rd +% 1) & 0x3F);
}
/// Push next input frame from link ring buffer (`0x080314F8`).
pub fn pushLinkInputFrame() callconv(.c) void {
    if (!abi.enter(0x080314F8)) return;
    if (comptime hal.config.is_native) {
        pushLinkInputFrameNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            shared.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[4] = 0x0;
            rt.r[5] = types.addr.link_ring_buf_ptr;
            rt.cpuAdd(&rt.r[7], rt.r[5], 0x0, true);
            rt.r[6] = 0x82 << 2;
            continue :blk 1;
        },
        1 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(rt.r[7]);
            rt.r[2] = rt.r[4] << 1;
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[6], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x5) << 3;
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.write16(rt.r[3], abi.read16(rt.r[1]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 1;
            continue :blk 2;
        },
        2 => {
            abi.fetches(17);
            rt.r[1] = abi.read32(rt.r[5]);
            rt.cpuAdd(&rt.r[0], abi.read8(rt.r[1] +% 0x5), 0x1, true);
            abi.write8(rt.r[1] +% 0x5, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[5]);
            rt.r[0] = 0x3F & abi.read8(rt.r[1] +% 0x5);
            abi.write8(rt.r[1] +% 0x5, @truncate(rt.r[0]));
            shared.popRegsSeq(&.{ 4, 5, 6, 7 });
            shared.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Resolve per-player keymasks from `link_ring_buf[+0x208]` and apply to `frame_input_state[0..3]` via `0x080111A8` (`0x08031544`).
pub fn applyLinkInputFrameToPlayersNative() void {
    var any_special: u32 = 0;
    var any_mismatch: u32 = 0;
    const rb = mem.readU32(types.addr.link_ring_buf_ptr);
    const tm = mem.readU32(types.addr.turn_mode_ptr);
    const local_slot: i8 = @bitCast(mem.readU8(tm +% 6));
    const local_seq = (mem.readU16(rb +% 0x208 +% @as(u32, @bitCast(@as(i32, local_slot) *% 2))) & 0x1C00) >> 10;

    var keys: [4]u16 = .{ 0, 0, 0, 0 };
    for (0..4) |p_usize| {
        const p: i8 = @intCast(p_usize);
        keys[p_usize] = 0;
        if (isLinkPlayerConnectedNative(p)) {
            const rb_cur = mem.readU32(types.addr.link_ring_buf_ptr);
            const w = mem.readU16(rb_cur +% 0x208 +% (@as(u32, @intCast(p_usize)) << 1));
            const is_special = (w == 0xFFFF or w == 0x5FFF or w == 0x7FFF or (w & 0x8000) == 0);
            if (is_special) any_special +%= 1;
            const p_seq = (w & 0x1C00) >> 10;
            if (p_seq != local_seq) any_mismatch +%= 1;
        }
    }

    for (0..4) |p_usize| {
        const p: i8 = @intCast(p_usize);
        if (isLinkPlayerConnectedNative(p)) {
            if (any_mismatch != 0) {
                keys[p_usize] = 0;
            } else if (any_special == 0) {
                const rb_cur = mem.readU32(types.addr.link_ring_buf_ptr);
                keys[p_usize] = mem.readU16(rb_cur +% 0x208 +% (@as(u32, @intCast(p_usize)) << 1)) & 0x3FF;
            } else {
                keys[p_usize] = mem.readU16(types.addr.frame_input_state +% (@as(u32, @intCast(p_usize)) *% 0x14) +% 6);
            }
        }
    }

    const tm2 = mem.readU32(types.addr.turn_mode_ptr);
    if (any_mismatch != 0) {
        mem.writeU8(tm2 +% 0x1B, mem.readU8(tm2 +% 0x1B) +% 1);
    } else {
        mem.writeU8(tm2 +% 0x1B, 0);
    }

    for (0..4) |p_usize| {
        rt.r[0] = types.addr.frame_input_state +% (@as(u32, @intCast(p_usize)) *% 0x14);
        rt.r[1] = keys[p_usize];
        _ = shared.callAbiPreservingLr(low_peel_6.func_080111A8, 0x08031693);
    }
}
/// Apply link input frame to per-player `frame_input_state` (`0x08031544`).
pub fn applyLinkInputFrameToPlayers() callconv(.c) void {
    if (!abi.enter(0x08031544)) return;
    if (comptime hal.config.is_native) {
        applyLinkInputFrameToPlayersNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(26);
            shared.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            shared.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x8;
            rt.r[9] = 0x0;
            rt.r[8] = 0x0;
            rt.r[1] = abi.read32(types.addr.link_ring_buf_ptr);
            rt.r[0] = abi.read32(types.addr.turn_mode_ptr);
            rt.r[0] = rt.asrConst(@as(u32, abi.read8(rt.r[0] +% 0x6)) << 24, 23);
            rt.r[2] = 0x82 << 2;
            rt.r[1] = abi.read16(rt.r[1] +% rt.r[2] +% rt.r[0]);
            rt.r[0] = 0xE0 << 5;
            rt.r[7] = (rt.r[0] & rt.r[1]) >> 10;
            rt.r[6] = 0x0;
            rt.r[4] = rt.r[13];
            rt.r[5] = 0x0;
            rt.r[10] = 0x5FFF;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.write16(rt.r[4], 0);
            rt.r[0] = @bitCast(abi.signExtend8(@truncate(rt.r[6])));
            if (!abi.call(isLinkPlayerConnected, 0x0803158D)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            rt.r[0] = rt.r[0] << 24;
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 4;
            continue :blk 3;
        },
        3 => {
            abi.fetches(11);
            rt.r[0] = types.addr.link_ring_buf_ptr;
            rt.r[2] = abi.read32(rt.r[0]) +% (0x82 << 2) +% rt.r[5];
            rt.r[1] = abi.read16(rt.r[2]);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.r[0] = 0xFFFF;
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) continue :blk 6;
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 1;
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            rt.r[0] = abi.read16(rt.r[2]);
            rt.cpuSub(null, rt.r[0], rt.r[10], true);
            if (rt.CPU_Z) continue :blk 6;
            continue :blk 8;
        },
        6 => {
            abi.fetches(3);
            rt.r[9] +%= 0x1;
            continue :blk 9;
        },
        7 => {
            abi.fetches(5);
            rt.r[6] = 0x0;
            rt.r[7] = types.addr.frame_input_state;
            rt.r[4] = rt.r[13];
            rt.r[5] = 0x0;
            continue :blk 10;
        },
        8 => {
            abi.fetches(4);
            rt.r[1] = abi.read16(rt.r[2]);
            rt.r[0] = 0x7FFF;
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) continue :blk 6;
            continue :blk 11;
        },
        9 => {
            abi.fetches(11);
            rt.r[0] = abi.read16(abi.read32(rt.r[3]) +% (0x82 << 2) +% rt.r[5]);
            rt.r[2] = 0xE0 << 5;
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.r[0] = (rt.r[0] & rt.r[1]) >> 10;
            rt.cpuSub(null, rt.r[0], rt.r[7], true);
            if (rt.CPU_Z) continue :blk 4;
            continue :blk 12;
        },
        10 => {
            abi.fetches(3);
            rt.r[0] = @bitCast(abi.signExtend8(@truncate(rt.r[6])));
            if (!abi.call(isLinkPlayerConnected, 0x08031601)) return;
            continue :blk 13;
        },
        11 => {
            abi.fetches(7);
            rt.r[0] = abi.read16(rt.r[2]);
            rt.r[2] = 0x80 << 8;
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.r[0] = rt.r[0] & rt.r[1];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 9;
            continue :blk 6;
        },
        12 => {
            abi.fetches(3);
            rt.r[8] +%= 0x1;
            continue :blk 4;
        },
        13 => {
            abi.fetches(4);
            rt.r[0] = rt.r[0] << 24;
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 15;
            continue :blk 14;
        },
        14 => {
            abi.fetches(3);
            rt.r[1] = rt.r[9];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) continue :blk 17;
            continue :blk 16;
        },
        15 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x14, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 10;
            continue :blk 18;
        },
        16 => {
            abi.fetches(3);
            rt.r[2] = rt.r[8];
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) continue :blk 20;
            continue :blk 19;
        },
        17 => {
            abi.fetches(3);
            rt.r[0] = rt.r[8];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 21;
            continue :blk 20;
        },
        18 => {
            abi.fetches(3);
            rt.r[1] = rt.r[8];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) continue :blk 23;
            continue :blk 22;
        },
        19 => {
            abi.fetches(10);
            rt.r[0] = abi.read16(abi.read32(types.addr.link_ring_buf_ptr) +% (0x82 << 2) +% rt.r[5]);
            rt.cpuAdd(&rt.r[1], 0x3FF, 0x0, true);
            rt.r[0] = rt.r[0] & rt.r[1];
            continue :blk 24;
        },
        20 => {
            abi.fetches(2);
            rt.r[0] = 0x0;
            continue :blk 24;
        },
        21 => {
            abi.fetches(2);
            rt.r[0] = abi.read16(rt.r[7] +% 0x6);
            continue :blk 24;
        },
        22 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(types.addr.turn_mode_ptr);
            rt.cpuAdd(&rt.r[0], abi.read8(rt.r[1] +% 0x1B), 0x1, true);
            abi.write8(rt.r[1] +% 0x1B, @truncate(rt.r[0]));
            continue :blk 25;
        },
        23 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(types.addr.turn_mode_ptr);
            rt.r[2] = rt.r[8];
            abi.write8(rt.r[0] +% 0x1B, @truncate(rt.r[2]));
            continue :blk 25;
        },
        24 => {
            abi.fetches(2);
            abi.write16(rt.r[4], @truncate(rt.r[0]));
            continue :blk 15;
        },
        25 => {
            abi.fetches(5);
            rt.r[4] = rt.r[13];
            rt.r[5] = 0x0;
            rt.r[7] = types.addr.frame_input_state;
            rt.r[6] = 0x3;
            continue :blk 26;
        },
        26 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[7], true);
            rt.r[1] = abi.read16(rt.r[4]);
            if (!abi.call(low_peel_6.func_080111A8, 0x08031693)) return;
            continue :blk 27;
        },
        27 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x14, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 26;
            continue :blk 28;
        },
        28 => {
            abi.fetches(12);
            rt.r[13] +%= 0x8;
            shared.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            shared.popRegsSeq(&.{ 4, 5, 6, 7 });
            shared.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Return whether link replay input mode is active (`turn_mode_ptr[+1] == 2`) (`0x080316B4`).
pub fn isLinkReplayInputActiveNative() bool {
    return mem.readU8(mem.readU32(types.addr.turn_mode_ptr) +% 1) == 2;
}
/// Return whether link replay input mode is active (`0x080316B4`).
pub fn isLinkReplayInputActive() callconv(.c) void {
    if (!abi.enter(0x080316B4)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(isLinkReplayInputActiveNative());
        abi.retLr();
        return;
    }
    abi.fetches(8);
    const val = abi.read8(abi.read32(types.addr.turn_mode_ptr) +% 1);
    rt.cpuSub(null, val, 0x2, true);
    rt.r[0] = @intFromBool(val == 2);
    abi.fetches(3);
    abi.retLr();
}

/// Poll `REG_KEYINPUT`, exchange via `link_ring_buf`, check frame parity across connected players, and return combined keymask (`0x080316CC`).
pub fn pollAndSyncLinkInputFrameNative() u16 {
    const tm = mem.readU32(types.addr.turn_mode_ptr);
    if (mem.readU8(types.addr.battle_ui_state +% 0x32) == 0 or mem.readU8(tm +% 1) != 2) {
        mem.writeU8(tm +% 0x1B, 0);
        return mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 6);
    }

    if (mem.readU8(tm +% 6) != 0) {
        while (mem.readU32(types.addr.link_sio_active_flag) == 0) {
            if (mem.readU16(mem.readU32(types.addr.turn_mode_ptr) +% 4) == 2) break;
        }
    }

    mem.writeU16(types.addr.reg_ime, 0);
    mem.writeU32(types.addr.link_sio_active_flag, 0);
    mem.writeU16(types.addr.reg_ime, 1);
    pushLinkInputFrameNative();

    const rb = mem.readU32(types.addr.link_ring_buf_ptr);
    const pressed: u16 = 0x3FF & ~mem.readU16(types.addr.reg_keyinput);
    const seq_bits: u16 = mem.readU16(rb) << 10;
    const mode_bits: u16 = mem.readU16(rb +% 2) << 13;
    mem.writeU16(rb +% 6, pressed | seq_bits | 0x8000 | mode_bits);

    var combined: u16 = 0;
    for (0..4) |p_usize| {
        if (isLinkPlayerConnectedNative(@intCast(p_usize))) {
            const rb_cur = mem.readU32(types.addr.link_ring_buf_ptr);
            const w = mem.readU16(rb_cur +% 0x208 +% (@as(u32, @intCast(p_usize)) << 1));
            if (w == 0xFFFF or w == 0x5FFF or w == 0x7FFF or (w & 0x8000) == 0) {
                mem.writeU16(rb_cur +% 0x210, mem.readU16(rb_cur +% 0x210) | 0xFFFF);
                mem.writeU8(mem.readU32(types.addr.turn_mode_ptr) +% 0x1B, 0);
                return mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 6);
            }
            if (((w & 0x1C00) >> 10) != mem.readU16(rb_cur)) {
                const tm2 = mem.readU32(types.addr.turn_mode_ptr);
                mem.writeU8(tm2 +% 0x1B, mem.readU8(tm2 +% 0x1B) +% 1);
                mem.writeU16(rb_cur +% 0x210, mem.readU16(rb_cur +% 0x210) | 0xFFFF);
                return 0;
            }
            combined |= (w & 0x3FF);
        }
    }

    const rb_end = mem.readU32(types.addr.link_ring_buf_ptr);
    mem.writeU16(rb_end +% 0x210, combined);
    mem.writeU8(mem.readU32(types.addr.turn_mode_ptr) +% 0x1B, 0);
    return mem.readU16(mem.readU32(types.addr.link_ring_buf_ptr) +% 0x210);
}
/// Poll and sync link input frame (`0x080316CC`).
pub fn pollAndSyncLinkInputFrame() callconv(.c) void {
    if (!abi.enter(0x080316CC)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = pollAndSyncLinkInputFrameNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            shared.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            shared.pushRegs(&.{ 5, 6, 7 });
            rt.r[8] = 0x0;
            rt.r[0] = abi.read8(types.addr.battle_ui_state +% 0x32);
            rt.r[1] = types.addr.turn_mode_ptr;
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.r[2] = abi.read32(rt.r[1]);
            rt.r[0] = abi.read8(rt.r[2] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) continue :blk 4;
            continue :blk 3;
        },
        2 => {
            continue :blk 5;
        },
        3 => {
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[2] +% 0x6);
            rt.r[3] = types.addr.link_sio_active_flag;
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 7;
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(rt.r[1]);
            abi.write8(rt.r[1] +% 0x1B, 0);
            continue :blk 8;
        },
        6 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 7;
            continue :blk 9;
        },
        7 => {
            abi.fetches(8);
            rt.r[1] = types.addr.reg_ime;
            abi.write16(rt.r[1], 0);
            abi.write32(rt.r[3], 0);
            abi.write16(rt.r[1], 1);
            if (!abi.call(pushLinkInputFrame, 0x08031723)) return;
            continue :blk 10;
        },
        8 => {
            abi.fetches(4);
            rt.r[0] = abi.read16(abi.read32(types.addr.ai_input_state_ptr_31b4) +% 0x6);
            continue :blk 11;
        },
        9 => {
            abi.fetches(2);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            continue :blk 12;
        },
        10 => {
            abi.fetches(23);
            rt.r[3] = abi.read32(types.addr.link_ring_buf_ptr);
            rt.r[0] = abi.read16(types.addr.reg_keyinput);
            rt.cpuAdd(&rt.r[1], 0x3FF, 0x0, true);
            rt.r[1] = rt.r[1] & ~rt.r[0];
            rt.r[0] = (abi.read16(rt.r[3]) << 10) | (0x80 << 8);
            rt.r[1] = rt.r[1] | rt.r[0] | (abi.read16(rt.r[3] +% 0x2) << 13);
            abi.write16(rt.r[3] +% 0x6, @truncate(rt.r[1]));
            rt.r[4] = 0x0;
            rt.r[10] = 0xFFFF0000;
            rt.r[7] = 0x5FFF;
            rt.r[9] = 0x5FFF;
            continue :blk 13;
        },
        11 => {
            abi.fetches(11);
            shared.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            shared.popRegsSeq(&.{ 4, 5, 6, 7 });
            shared.popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        12 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 7;
            continue :blk 14;
        },
        13 => {
            abi.fetches(3);
            rt.r[0] = @bitCast(abi.signExtend8(@truncate(rt.r[4])));
            if (!abi.call(isLinkPlayerConnected, 0x0803175B)) return;
            continue :blk 15;
        },
        14 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(abi.read32(rt.r[1]) +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) continue :blk 12;
            continue :blk 7;
        },
        15 => {
            abi.fetches(4);
            rt.r[0] = rt.r[0] << 24;
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 17;
            continue :blk 16;
        },
        16 => {
            abi.fetches(13);
            rt.r[6] = types.addr.link_ring_buf_ptr;
            rt.r[3] = abi.read32(rt.r[6]);
            rt.r[0] = rt.r[4] << 1;
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x82 << 2, true);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[2]);
            rt.r[5] = rt.r[10] >> 16;
            rt.r[12] = rt.r[5];
            rt.cpuAdd(&rt.r[5], rt.r[6], 0x0, true);
            rt.cpuSub(null, rt.r[0], rt.r[12], true);
            if (rt.CPU_Z) continue :blk 18;
            continue :blk 19;
        },
        17 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 13;
            continue :blk 20;
        },
        18 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[5]) +% (0x84 << 2);
            rt.r[0] = abi.read16(rt.r[1]) | 0xFFFF;
            abi.write16(rt.r[1], @truncate(rt.r[0]));
            continue :blk 8;
        },
        19 => {
            abi.fetches(4);
            rt.r[0] = abi.read16(rt.r[2]);
            rt.cpuSub(null, rt.r[0], rt.r[9], true);
            if (rt.CPU_Z) continue :blk 18;
            continue :blk 21;
        },
        20 => {
            abi.fetches(14);
            rt.r[3] = types.addr.link_ring_buf_ptr;
            rt.r[2] = 0x84 << 2;
            rt.cpuAdd(&rt.r[0], abi.read32(rt.r[3]), rt.r[2], true);
            rt.r[1] = 0x0;
            rt.r[4] = rt.r[8];
            abi.write16(rt.r[0], @truncate(rt.r[4]));
            rt.r[0] = abi.read32(types.addr.turn_mode_ptr);
            abi.write8(rt.r[0] +% 0x1B, 0);
            rt.r[0] = abi.read16(abi.read32(rt.r[3]) +% rt.r[2]);
            continue :blk 11;
        },
        21 => {
            abi.fetches(4);
            rt.r[1] = abi.read16(rt.r[2]);
            rt.r[0] = 0x7FFF;
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) continue :blk 18;
            continue :blk 22;
        },
        22 => {
            abi.fetches(7);
            rt.r[0] = abi.read16(rt.r[2]);
            rt.r[7] = 0x80 << 8;
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.r[0] = rt.r[0] & rt.r[1];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 23;
            continue :blk 18;
        },
        23 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[2]);
            rt.r[5] = 0xE0 << 5;
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.r[0] = (rt.r[0] & rt.r[1]) >> 10;
            rt.r[1] = abi.read16(rt.r[3]);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) continue :blk 25;
            continue :blk 24;
        },
        24 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[2]);
            rt.cpuAdd(&rt.r[1], 0x3FF, 0x0, true);
            rt.r[0] = rt.r[0] & rt.r[1];
            rt.r[1] = rt.r[8] | rt.r[0];
            rt.r[8] = rt.r[1];
            continue :blk 17;
        },
        25 => {
            abi.fetches(14);
            rt.r[1] = abi.read32(types.addr.turn_mode_ptr);
            rt.cpuAdd(&rt.r[0], abi.read8(rt.r[1] +% 0x1B), 0x1, true);
            abi.write8(rt.r[1] +% 0x1B, @truncate(rt.r[0]));
            rt.r[5] = 0x84 << 2;
            rt.r[1] = abi.read32(rt.r[6]) +% rt.r[5];
            rt.r[0] = rt.r[12] | abi.read16(rt.r[1]);
            abi.write16(rt.r[1], @truncate(rt.r[0]));
            rt.r[0] = 0x0;
            continue :blk 11;
        },
        else => unreachable,
    }
}

/// Set `turn_mode_ptr[+4] = 5` (`0x08031870`).
pub fn setLinkStateToPhase5Native() void {
    mem.writeU16(mem.readU32(types.addr.turn_mode_ptr) +% 4, 5);
}
/// Set link state phase to `5` (`0x08031870`).
pub fn setLinkStateToPhase5() callconv(.c) void {
    if (!abi.enter(0x08031870)) return;
    if (comptime hal.config.is_native) {
        setLinkStateToPhase5Native();
        abi.retLr();
        return;
    }
    abi.fetches(7);
    const tm = abi.read32(types.addr.turn_mode_ptr);
    rt.r[1] = tm;
    abi.setRegNz(&rt.r[0], 5);
    abi.write16(tm +% 4, 5);
    abi.retLr();
}


test "entity table stride matches GBA layout" {
    try std.testing.expectEqual(@as(u32, 0x0201_AB59), shared.entityFieldAddr(0x0201_AB34, 0, 0x25));
    try std.testing.expectEqual(@as(u32, 0x0201_ABC1), shared.entityFieldAddr(0x0201_AB34, 1, 0x25));
    try std.testing.expectEqual(@as(u32, 0x0300_4310), types.addr.battle_ui_state);
    try std.testing.expect(@TypeOf(stepLinkSioBaudOrTimeoutNative) == fn () void);
    try std.testing.expect(@TypeOf(checkLinkSioWordsAndAdvanceNative) == fn (u16, u16, u16, u16) void);
    try std.testing.expect(@TypeOf(startLinkTm3TimerNative) == fn (u16) void);
    try std.testing.expect(@TypeOf(onLinkSioIrqTimerRearmNative) == fn () void);
    try std.testing.expect(@TypeOf(onLinkMultiplayIrqNative) == fn () void);
    try std.testing.expect(@TypeOf(resetLinkSessionStateNative) == fn () void);
    try std.testing.expect(@TypeOf(initLinkSessionAfterHandshakeNative) == fn () void);
    try std.testing.expect(@TypeOf(tickLinkConnectionWatchdogNative) == fn () u8);
    try std.testing.expect(@TypeOf(isLinkPlayerConnectedNative) == fn (i8) bool);
    try std.testing.expect(@TypeOf(isLinkPlayerMask8BitSetNative) == fn (i8) bool);
    try std.testing.expect(@TypeOf(areAllConnectedPlayersReadyNative) == fn () bool);
    try std.testing.expect(@TypeOf(getLocalLinkPlayerSlotNative) == fn () i8);
    try std.testing.expect(@TypeOf(buildConnectedLinkMaskFrom8Native) == fn () i8);
    try std.testing.expect(@TypeOf(countConnectedLinkPlayersNative) == fn () i8);
    try std.testing.expect(@TypeOf(enqueueLinkSendPacketNative) == fn (u32, u16) i32);
    try std.testing.expect(@TypeOf(dequeueLinkRecvPacketNative) == fn (i8, u32) i16);
    try std.testing.expect(@TypeOf(sendLinkSyncWordNative) == fn (u32, i32) i32);
    try std.testing.expect(@TypeOf(readLinkRecvFrameWordsNative) == fn (u32, u32) i32);
    try std.testing.expect(@TypeOf(processLinkIncomingPacketsNative) == fn () void);
    try std.testing.expect(@TypeOf(mergeLinkArmySaveRecordsNative) == fn (u16, u32) void);
    try std.testing.expect(@TypeOf(resetLinkInputSyncBuffersNative) == fn () void);
    try std.testing.expect(@TypeOf(pushLinkInputFrameNative) == fn () void);
    try std.testing.expect(@TypeOf(applyLinkInputFrameToPlayersNative) == fn () void);
    try std.testing.expect(@TypeOf(isLinkReplayInputActiveNative) == fn () bool);
    try std.testing.expect(@TypeOf(pollAndSyncLinkInputFrameNative) == fn () u16);
    try std.testing.expect(@TypeOf(setLinkStateToPhase5Native) == fn () void);
}

