//! Lifted Advance Wars UI, menus, result screens, BG tilemaps & fade transitions (`0x0803D038..0x0807660C`).

const std = @import("std");
const state = @import("../state.zig");
const rt = @import("runtime");
const legacy_clusters = @import("../legacy_clusters.zig");
const proc = @import("../proc.zig");
const crt = @import("../crt.zig");
const abi = @import("../abi.zig");
const ai = @import("../ai.zig");
const battle = @import("../battle.zig");
const bios = @import("../bios.zig");
const campaign = @import("../campaign.zig");
const co = @import("../co.zig");
const dispatch = @import("../dispatch.zig");
const dma = @import("../dma.zig");
const hal = @import("../hal.zig");
const hw = @import("../hw.zig");
const map = @import("../map.zig");
const math = @import("../math.zig");
const mem = @import("../mem.zig");
const proc_mod = @import("../proc.zig");
const sound = @import("../sound.zig");
const sprite_anim = @import("../sprite_anim.zig");
const state_mod = @import("../state.zig");
const turn = @import("../turn.zig");
const types = @import("../types.zig");
const unit = @import("../unit.zig");

const facade = @import("../ui.zig");
const shared = @import("shared.zig");

/// Typed cross-module bridge drawing a UI panel (`campaign.scoring.campaignScoringRankBadgeGetAbi`).
pub inline fn drawUiPanelCall(comptime ret_addr: u32) bool {
    return abi.call(campaign.scoring.campaignScoringRankBadgeGetAbi, ret_addr);
}


/// Encode a 4bpp GBA screen entry `(tile_id | (hflip_pal_fields))`.
pub inline fn encodeScreenEntry(tile: u16, pal_bank: u16, extra: u16) u16 {
    return (tile +% (pal_bank << 12)) | (extra << 10);
}


/// Ease banner sprite scale from >0x103 down toward 0x100 (`0x080267C4`).
pub fn stepBannerBounceInProcNative() void {
    const proc_idx = mem.readI16(types.addr.active_proc_idx);
    rt.r[0] = @bitCast(@as(i32, proc_idx));
    _ = shared.callAbiPreservingLr(proc.procAnimPosXSetAbi, 0x080267D1);
    const cur: u16 = @truncate(rt.r[0]);
    const next: u16 = if (cur > 0x103) blk: {
        const delta = @divTrunc(@as(i32, cur) - 0x100, 2);
        break :blk @truncate(@as(u32, @bitCast(@as(i32, cur) - delta)));
    } else 0x100;

    const proc_idx2 = mem.readI16(types.addr.active_proc_idx);
    const next_i32: i32 = @as(i16, @bitCast(next));
    rt.r[0] = @bitCast(@as(i32, proc_idx2));
    rt.r[1] = @bitCast(next_i32);
    rt.r[2] = @bitCast(next_i32);
    _ = shared.callAbiPreservingLr(sprite_anim.animSetCoordXYAbi, 0x08026809);
}


/// Ease banner sprite scale toward 0x100 (`0x080267C4`).
pub fn stepBannerBounceInProc() callconv(.c) void {
    if (!abi.enter(0x080267C4)) return;
    if (comptime hal.config.is_native) {
        stepBannerBounceInProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            abi.pushLr();
            rt.r[0] = abi.read32(0x080267E0);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            if (!abi.call(proc.procAnimPosXSetAbi, 0x080267D1)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.r[0] = abi.read32(0x080267E4);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x0802680C);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            continue :blk 4;
        },
        4 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08026810);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            if (!abi.call(sprite_anim.animSetCoordXYAbi, 0x08026809)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Ease banner sprite scale down and clear proc slot at `0x104` (`0x08026824`).
pub fn stepBannerBounceOutProcNative() void {
    const proc_idx = mem.readI16(types.addr.active_proc_idx);
    rt.r[0] = @bitCast(@as(i32, proc_idx));
    _ = shared.callAbiPreservingLr(proc.procAnimPosXSetAbi, 0x08026831);
    const cur: u16 = @truncate(rt.r[0]);
    const delta = @divTrunc(@as(i32, cur) - 0x100, 2);
    var next: u16 = @truncate(@as(u32, @bitCast(@as(i32, cur) - delta)));

    if (@as(i32, next) - 0x100 == 4) {
        next = 0x100;
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = shared.callAbiPreservingLr(proc.procSlotFlagsClearBit1Abi, 0x08026855);
    }

    const proc_idx2 = mem.readI16(types.addr.active_proc_idx);
    const next_i32: i32 = @as(i16, @bitCast(next));
    rt.r[0] = @bitCast(@as(i32, proc_idx2));
    rt.r[1] = @bitCast(next_i32);
    rt.r[2] = @bitCast(next_i32);
    _ = shared.callAbiPreservingLr(sprite_anim.animSetCoordXYAbi, 0x08026863);
}


/// Ease banner sprite scale down and clear proc at `0x104` (`0x08026824`).
pub fn stepBannerBounceOutProc() callconv(.c) void {
    if (!abi.enter(0x08026824)) return;
    if (comptime hal.config.is_native) {
        stepBannerBounceOutProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[5] = abi.read32(0x08026868);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            if (!abi.call(proc.procAnimPosXSetAbi, 0x08026831)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.r[2] = abi.read32(0x0802686C);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.cpuSub(&rt.r[0], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[2], rt.r[4], rt.r[2], true);
            rt.cpuSub(null, rt.r[2], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            abi.setRegNz(&rt.r[2], rt.r[4] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            if (!abi.call(sprite_anim.animSetCoordXYAbi, 0x08026863)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            if (!proc_mod.clearProcSlotCall(0x08026855)) return;
            continue :blk 2;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Step day banner zoom table `day_banner_zoom_scale_table`, clearing proc when scale reaches `0x100` (`0x080278E8`).
pub fn stepDayBannerZoomProcNative() void {
    const proc_idx = mem.readI16(types.addr.active_proc_idx);
    const slot_addr = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, proc_idx) *% @as(i32, types.proc_slot_stride)));
    const next_cnt = mem.readU16(slot_addr +% types.ProcSlot.param_24_off) +% 1;
    mem.writeU16(slot_addr +% types.ProcSlot.param_24_off, next_cnt);

    const tbl = types.addr.day_banner_zoom_scale_table;
    const p1 = mem.readI16(types.addr.active_proc_idx);
    const s1 = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, p1) *% @as(i32, types.proc_slot_stride)));
    const c1 = mem.readI16(s1 +% types.ProcSlot.param_24_off);
    rt.r[0] = @bitCast(@as(i32, p1));
    rt.r[1] = @bitCast(@as(i32, mem.readI16(tbl +% (@as(u32, @bitCast(@as(i32, c1))) << 1))));
    _ = shared.callAbiPreservingLr(sprite_anim.animSetCoordXAbi, 0x0802791F);

    const p2 = mem.readI16(types.addr.active_proc_idx);
    const s2 = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, p2) *% @as(i32, types.proc_slot_stride)));
    const c2 = mem.readI16(s2 +% types.ProcSlot.param_24_off);
    rt.r[0] = @bitCast(@as(i32, p2));
    rt.r[1] = @bitCast(@as(i32, mem.readI16(tbl +% (@as(u32, @bitCast(@as(i32, c2))) << 1))));
    _ = shared.callAbiPreservingLr(sprite_anim.animSetCoordYAbi, 0x0802793B);

    const p3 = mem.readI16(types.addr.active_proc_idx);
    const s3 = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, p3) *% @as(i32, types.proc_slot_stride)));
    const c3 = mem.readI16(s3 +% types.ProcSlot.param_24_off);
    if (mem.readU16(tbl +% (@as(u32, @bitCast(@as(i32, c3))) << 1)) == 0x100) {
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = shared.callAbiPreservingLr(proc.procSlotFlagsClearBit1Abi, 0x0802795F);
    }
}


/// Step day banner zoom table (`0x080278E8`).
pub fn stepDayBannerZoomProc() callconv(.c) void {
    if (!abi.enter(0x080278E8)) return;
    if (comptime hal.config.is_native) {
        stepDayBannerZoomProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(29);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[4] = abi.read32(0x08027964);
            rt.r[6] = abi.read32(0x08027968);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x24);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write16(rt.r[0] +% 0x24, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            rt.r[5] = abi.read32(0x0802796C);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[2], 0x24);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            if (!abi.call(sprite_anim.animSetCoordXAbi, 0x0802791F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[2], 0x24);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            if (!abi.call(sprite_anim.animSetCoordYAbi, 0x0802793B)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0x24);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        4 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            if (!proc_mod.clearProcSlotCall(0x0802795F)) return;
            continue :blk 3;
        },
        else => unreachable,
    }
}


/// Halve day banner Y scale down toward 16, freeing proc at <=16 (`0x08027970`).
pub fn stepDayBannerFadeInProcNative() void {
    const proc_idx = mem.readI16(types.addr.active_proc_idx);
    rt.r[0] = @bitCast(@as(i32, proc_idx));
    _ = shared.callAbiPreservingLr(proc.procAnimPosYSetAbi, 0x0802797D);
    const cur: i16 = @truncate(@as(i32, @bitCast(rt.r[0])));
    const next: i16 = @truncate(@as(i32, cur) - @divTrunc(@as(i32, cur), 2));

    const proc_idx2 = mem.readI16(types.addr.active_proc_idx);
    if (next > 0x10) {
        rt.r[0] = @bitCast(@as(i32, proc_idx2));
        rt.r[1] = @bitCast(@as(i32, next));
        _ = shared.callAbiPreservingLr(sprite_anim.animSetCoordYAbi, 0x080279B1);
    } else {
        rt.r[0] = @bitCast(@as(i32, proc_idx2));
        rt.r[1] = 1;
        _ = shared.callAbiPreservingLr(sprite_anim.animSetCoordYAbi, 0x0802799B);

        rt.r[0] = @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)));
        _ = shared.callAbiPreservingLr(proc.procSlotReleaseAbi, 0x080279A3);
    }
}


/// Halve day banner Y scale (`0x08027970`).
pub fn stepDayBannerFadeInProc() callconv(.c) void {
    if (!abi.enter(0x08027970)) return;
    if (comptime hal.config.is_native) {
        stepDayBannerFadeInProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[4] = abi.read32(0x080279A4);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            if (!abi.call(proc.procAnimPosYSetAbi, 0x0802797D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuSub(null, rt.r[1], 0x10, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            if (!abi.call(sprite_anim.animSetCoordYAbi, 0x080279B1)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(sprite_anim.animSetCoordYAbi, 0x0802799B)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            if (!abi.call(proc.procSlotReleaseAbi, 0x080279A3)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(3);
            continue :blk 4;
        },
        else => unreachable,
    }
}


/// Step CO blend fade-out (`co_fade_level_1e60 = t/4`, `co_fade_inv_2f30 = 16 - t/4`) over 32 frames (`0x080279B8`).
pub fn stepCoFadeOutProcNative() void {
    const proc_idx = mem.readI16(types.addr.active_proc_idx);
    const slot_addr = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, proc_idx) *% @as(i32, types.proc_slot_stride)));
    const t = mem.readI16(slot_addr +% types.ProcSlot.timer_1e_off);
    mem.writeU16(types.addr.co_fade_level_1e60, @truncate(@as(u32, @bitCast(@divTrunc(@as(i32, t), 4)))));

    const p2 = mem.readI16(types.addr.active_proc_idx);
    const s2 = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, p2) *% @as(i32, types.proc_slot_stride)));
    const t2 = mem.readI16(s2 +% types.ProcSlot.timer_1e_off);
    mem.writeU16(types.addr.co_fade_inv_2f30, @truncate(@as(u32, @bitCast(0x10 - @divTrunc(@as(i32, t2), 4)))));

    const p3 = mem.readI16(types.addr.active_proc_idx);
    const s3 = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, p3) *% @as(i32, types.proc_slot_stride)));
    const nt = mem.readU16(s3 +% types.ProcSlot.timer_1e_off) +% 1;
    mem.writeU16(s3 +% types.ProcSlot.timer_1e_off, nt);
    if (@as(i16, @bitCast(nt)) > 0x20) {
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = shared.callAbiPreservingLr(proc.procSlotFlagsClearBit1Abi, 0x08027A1B);
    }
}


/// Step CO blend fade-out (`0x080279B8`).
pub fn stepCoFadeOutProc() callconv(.c) void {
    if (!abi.enter(0x080279B8)) return;
    if (comptime hal.config.is_native) {
        stepCoFadeOutProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[4] = abi.read32(0x08027A20);
            rt.r[3] = abi.read32(0x08027A24);
            rt.r[2] = abi.read32(0x08027A28);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 2));
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = abi.read32(0x08027A2C);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[5]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[5], 0x1E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[5]));
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3, true);
            continue :blk 1;
        },
        3 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3, true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(19);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 2));
            abi.setRegNz(&rt.r[0], 0x10);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x1E);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write16(rt.r[0] +% 0x1E, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuSub(null, rt.r[1], 0x20, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            if (!proc_mod.clearProcSlotCall(0x08027A1B)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Step CO blend fade-in (`co_fade_level_1e60 = 8 - t/4`, `co_fade_inv_2f30 = 8 + t/4`) over 32 frames (`0x08027A30`).
pub fn stepCoFadeInProcNative() void {
    const proc_idx = mem.readI16(types.addr.active_proc_idx);
    const slot_addr = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, proc_idx) *% @as(i32, types.proc_slot_stride)));
    const t = mem.readI16(slot_addr +% types.ProcSlot.timer_1e_off);
    mem.writeU16(types.addr.co_fade_level_1e60, @truncate(@as(u32, @bitCast(8 - @divTrunc(@as(i32, t), 4)))));

    const p2 = mem.readI16(types.addr.active_proc_idx);
    const s2 = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, p2) *% @as(i32, types.proc_slot_stride)));
    const t2 = mem.readI16(s2 +% types.ProcSlot.timer_1e_off);
    mem.writeU16(types.addr.co_fade_inv_2f30, @truncate(@as(u32, @bitCast(8 + @divTrunc(@as(i32, t2), 4)))));

    const p3 = mem.readI16(types.addr.active_proc_idx);
    const s3 = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, p3) *% @as(i32, types.proc_slot_stride)));
    const nt = mem.readU16(s3 +% types.ProcSlot.timer_1e_off) +% 1;
    mem.writeU16(s3 +% types.ProcSlot.timer_1e_off, nt);
    if (@as(i16, @bitCast(nt)) > 0x20) {
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = shared.callAbiPreservingLr(proc.procSlotFlagsClearBit1Abi, 0x08027A95);
    }
}


/// Step CO blend fade-in (`0x08027A30`).
pub fn stepCoFadeInProc() callconv(.c) void {
    if (!abi.enter(0x08027A30)) return;
    if (comptime hal.config.is_native) {
        stepCoFadeInProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[4] = abi.read32(0x08027A9C);
            rt.r[3] = abi.read32(0x08027AA0);
            rt.r[2] = abi.read32(0x08027AA4);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[5], 0x1E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[5]));
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 2));
            abi.setRegNz(&rt.r[0], 0x8);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = abi.read32(0x08027AA8);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3, true);
            continue :blk 1;
        },
        3 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3, true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(18);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 2));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[5]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x1E);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write16(rt.r[0] +% 0x1E, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuSub(null, rt.r[1], 0x20, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            if (!proc_mod.clearProcSlotCall(0x08027A95)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Decrement day banner X/Y/Z anim fields by `(16, 16, 2)`, clearing proc when Z reaches 0 (`0x08027AB0`).
pub fn stepDayBannerShrinkProcNative() void {
    const p1 = mem.readI16(types.addr.active_proc_idx);
    rt.r[0] = @bitCast(@as(i32, p1));
    _ = shared.callAbiPreservingLr(proc.procAnimPosXSetAbi, 0x08027ABD);
    const vx: i16 = @truncate(@as(i32, @bitCast(rt.r[0])) -% 0x10);
    rt.r[0] = @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)));
    rt.r[1] = @bitCast(@as(i32, vx));
    _ = shared.callAbiPreservingLr(sprite_anim.animSetCoordXAbi, 0x08027ACF);

    const p2 = mem.readI16(types.addr.active_proc_idx);
    rt.r[0] = @bitCast(@as(i32, p2));
    _ = shared.callAbiPreservingLr(proc.procAnimPosYSetAbi, 0x08027AD7);
    const vy: i16 = @truncate(@as(i32, @bitCast(rt.r[0])) -% 0x10);
    rt.r[0] = @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)));
    rt.r[1] = @bitCast(@as(i32, vy));
    _ = shared.callAbiPreservingLr(sprite_anim.animSetCoordYAbi, 0x08027AE9);

    const p3 = mem.readI16(types.addr.active_proc_idx);
    rt.r[0] = @bitCast(@as(i32, p3));
    _ = shared.callAbiPreservingLr(proc.procAnimOffsetAddAbi, 0x08027AF1);
    const vz: i16 = @truncate(@as(i32, @bitCast(rt.r[0])) -% 2);
    rt.r[0] = @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)));
    rt.r[1] = @bitCast(@as(i32, vz));
    _ = shared.callAbiPreservingLr(sprite_anim.animSetField40Abi, 0x08027B05);

    if (vz == 0) {
        rt.r[0] = @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)));
        _ = shared.callAbiPreservingLr(sprite_anim.animUnhideOamAbi, 0x08027B11);

        rt.r[0] = @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)));
        rt.r[1] = 1;
        _ = shared.callAbiPreservingLr(proc.procAnimFrameSetAbi, 0x08027B1B);

        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = shared.callAbiPreservingLr(proc.procSlotFlagsClearBit1Abi, 0x08027B21);
    }
}


/// Decrement day banner X/Y/Z anim fields (`0x08027AB0`).
pub fn stepDayBannerShrinkProc() callconv(.c) void {
    if (!abi.enter(0x08027AB0)) return;
    if (comptime hal.config.is_native) {
        stepDayBannerShrinkProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[5] = abi.read32(0x08027B28);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            if (!abi.call(proc.procAnimPosXSetAbi, 0x08027ABD)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            rt.r[2] = abi.read32(0x08027B2C);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            if (!abi.call(sprite_anim.animSetCoordXAbi, 0x08027ACF)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            if (!abi.call(proc.procAnimPosYSetAbi, 0x08027AD7)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            rt.r[2] = abi.read32(0x08027B2C);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            if (!abi.call(sprite_anim.animSetCoordYAbi, 0x08027AE9)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            if (!abi.call(proc.procAnimOffsetAddAbi, 0x08027AF1)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            rt.r[1] = abi.read32(0x08027B30);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(sprite_anim.animSetField40Abi, 0x08027B05)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            if (!abi.call(sprite_anim.animUnhideOamAbi, 0x08027B11)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(proc.procAnimFrameSetAbi, 0x08027B1B)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            if (!proc_mod.clearProcSlotCall(0x08027B21)) return;
            continue :blk 7;
        },
        else => unreachable,
    }
}


/// Halve day banner X scale down toward 4, freeing proc at <=4 (`0x08027B34`).
pub fn stepDayBannerExpandProcNative() void {
    const proc_idx = mem.readI16(types.addr.active_proc_idx);
    rt.r[0] = @bitCast(@as(i32, proc_idx));
    _ = shared.callAbiPreservingLr(proc.procAnimPosXSetAbi, 0x08027B41);
    const cur: i16 = @truncate(@as(i32, @bitCast(rt.r[0])));
    const next: i16 = @truncate(@as(i32, cur) - @divTrunc(@as(i32, cur), 2));

    const proc_idx2 = mem.readI16(types.addr.active_proc_idx);
    if (next > 4) {
        rt.r[0] = @bitCast(@as(i32, proc_idx2));
        rt.r[1] = @bitCast(@as(i32, next));
        _ = shared.callAbiPreservingLr(sprite_anim.animSetCoordXAbi, 0x08027B75);
    } else {
        rt.r[0] = @bitCast(@as(i32, proc_idx2));
        rt.r[1] = 1;
        _ = shared.callAbiPreservingLr(sprite_anim.animSetCoordXAbi, 0x08027B5F);

        rt.r[0] = @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)));
        _ = shared.callAbiPreservingLr(proc.procSlotReleaseAbi, 0x08027B67);
    }
}


/// Halve day banner X scale (`0x08027B34`).
pub fn stepDayBannerExpandProc() callconv(.c) void {
    if (!abi.enter(0x08027B34)) return;
    if (comptime hal.config.is_native) {
        stepDayBannerExpandProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[4] = abi.read32(0x08027B68);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            if (!abi.call(proc.procAnimPosXSetAbi, 0x08027B41)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuSub(null, rt.r[1], 0x4, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            if (!abi.call(sprite_anim.animSetCoordXAbi, 0x08027B75)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(sprite_anim.animSetCoordXAbi, 0x08027B5F)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            if (!abi.call(proc.procSlotReleaseAbi, 0x08027B67)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(3);
            continue :blk 4;
        },
        else => unreachable,
    }
}


/// Step day banner sequence proc (`proc+0x1E` in `0..70`), cancelling on A/B/Start press (`0x08027C3C`).
pub fn stepDayBannerSequenceProcNative(proc_ptr: u32) void {
    const input_ptr = mem.readU32(types.addr.ai_input_state_ptr_31b4);
    const pressed = mem.readU16(input_ptr +% 4);
    if ((pressed & 0xB) != 0) {
        const shrink_rets = [_]u32{ 0x08027C57, 0x08027C5D, 0x08027C63, 0x08027C69, 0x08027C6F, 0x08027C75 };
        inline for (shrink_rets) |ret| {
            rt.r[0] = types.addr.day_banner_shrink_proc_def;
            _ = shared.callAbiPreservingLr(proc.procKillByScriptDefAbi, ret);
        }
        rt.r[0] = types.addr.day_banner_fade_proc_def;
        _ = shared.callAbiPreservingLr(proc.procKillByScriptDefAbi, 0x08027C7B);
        mem.writeU16(types.addr.co_power_proc_flag_31f4, 1);
        mem.writeU32(proc_ptr +% 8, 0);
        return;
    }

    const t = mem.readI16(proc_ptr +% types.ProcSlot.timer_1e_off);
    if (t <= 0x46) {
        const target = mem.readU32(0x0802_7CB0 +% (@as(u32, @bitCast(@as(i32, t))) << 2)) & ~@as(u32, 1);
        var spawn_digit = false;
        switch (target) {
            0x0802_7DCC => {
                mem.writeU16(proc_ptr +% types.ProcSlot.param_20_off, mem.readU16(proc_ptr +% types.ProcSlot.param_20_off) +% 0x10);
                if (mem.readU16(types.addr.day_counter) > 99 and mem.readU16(types.addr.day_counter) > 9) {
                    spawn_digit = true;
                }
            },
            0x0802_7DDA => {
                if (mem.readU16(types.addr.day_counter) > 9) {
                    spawn_digit = true;
                }
            },
            0x0802_7DE2 => {
                spawn_digit = true;
            },
            0x0802_7E08 => {
                mem.writeU32(proc_ptr +% 8, 0);
            },
            0x0802_7E0C => {},
            else => unreachable,
        }
        if (spawn_digit) {
            const px = mem.readU16(proc_ptr +% types.ProcSlot.param_20_off);
            const t_cur = mem.readI16(proc_ptr +% types.ProcSlot.timer_1e_off);
            const q = math.divSigned32(t_cur, 5);
            rt.r[0] = px;
            rt.r[1] = 0x50;
            rt.r[2] = (@as(u32, @bitCast(q)) << 20) >> 16;
            _ = shared.callAbiPreservingLr(battle.scene_ui.battleSpawnAnimSlotAtPosAbi, 0x08027DFD);
            mem.writeU16(proc_ptr +% types.ProcSlot.param_20_off, mem.readU16(proc_ptr +% types.ProcSlot.param_20_off) +% 0x18);
        }
    }
    mem.writeU16(proc_ptr +% types.ProcSlot.timer_1e_off, mem.readU16(proc_ptr +% types.ProcSlot.timer_1e_off) +% 1);
}


/// Step day banner sequence proc (`0x08027C3C`).
pub fn stepDayBannerSequenceProc() callconv(.c) void {
    if (!abi.enter(0x08027C3C)) return;
    if (comptime hal.config.is_native) {
        stepDayBannerSequenceProcNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x08027C88);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xB);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x46, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[4] = abi.read32(0x08027C8C);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!proc_mod.killProcByCallbackCall(0x08027C57)) return;
            continue :blk 5;
        },
        3 => {
            abi.fetches(3);
            continue :blk 6;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x08027CAC);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x08027DE2 => continue :blk 9,
                0x08027E0C => {
                    continue :blk 6;
                },
                0x08027DCC => continue :blk 7,
                0x08027DDA => continue :blk 8,
                0x08027E08 => continue :blk 10,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1);
            return;
        },
        5 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!proc_mod.killProcByCallbackCall(0x08027C5D)) return;
            continue :blk 11;
        },
        6 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[5] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[5] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 12;
        },
        7 => {
            abi.fetches(9);
            rt.r[0] = abi.read16(rt.r[5] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.write16(rt.r[5] +% 0x20, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08027E04);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x63, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08027E04);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x9, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(8);
            rt.r[4] = abi.read16(rt.r[5] +% 0x20);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], 0x5);
            if (!math.divSigned32Call(0x08027DEF)) return;
            continue :blk 13;
        },
        10 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[5] +% 0x8, rt.r[0]);
            continue :blk 6;
        },
        11 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!proc_mod.killProcByCallbackCall(0x08027C63)) return;
            continue :blk 14;
        },
        12 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        13 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 20);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x50);
            if (!abi.call(battle.scene_ui.battleSpawnAnimSlotAtPosAbi, 0x08027DFD)) return;
            continue :blk 15;
        },
        14 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!proc_mod.killProcByCallbackCall(0x08027C69)) return;
            continue :blk 16;
        },
        15 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[5] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x18, true);
            abi.write16(rt.r[5] +% 0x20, @truncate(rt.r[0]));
            continue :blk 6;
        },
        16 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!proc_mod.killProcByCallbackCall(0x08027C6F)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!proc_mod.killProcByCallbackCall(0x08027C75)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08027C90);
            if (!proc_mod.killProcByCallbackCall(0x08027C7B)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08027C94);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[5] +% 0x8, rt.r[0]);
            continue :blk 12;
        },
        else => unreachable,
    }
}


/// Draw day banner digits, BG2 tilemap, and centered X start into `proc_ptr + 0x20` (`0x08027E40`).
pub fn drawDayBannerDigitsNative(proc_ptr: u32) void {
    var day: u16 = mem.readU16(types.addr.day_counter);
    var slot: u16 = 5;
    while (true) {
        const digit: u16 = @truncate(math.modUnsigned32(day, 10));
        rt.r[0] = digit;
        rt.r[1] = slot;
        _ = shared.callAbiPreservingLr(battle.scene_ui.battleUploadPortraitVramSliceAbi, 0x08027E5F);
        slot -%= 1;
        day = day / 10;
        if (day == 0) break;
    }

    const label_glyphs = [_]struct { tile: u32, dst: u32, ret: u32 }{
        .{ .tile = 0xA, .dst = 0, .ret = 0x08027E7D },
        .{ .tile = 0xB, .dst = 1, .ret = 0x08027E85 },
        .{ .tile = 0xC, .dst = 2, .ret = 0x08027E8D },
    };
    inline for (label_glyphs) |g| {
        rt.r[0] = g.tile;
        rt.r[1] = g.dst;
        _ = shared.callAbiPreservingLr(battle.scene_ui.battleUploadPortraitVramSliceAbi, g.ret);
    }

    rt.r[0] = 0x080B_EAFC;
    rt.r[1] = 0x98 << 2;
    rt.r[2] = 0x20;
    _ = shared.callAbiPreservingLr(dma.copyMaskedPaletteAndCommitA, 0x08027E99);

    rt.r[0] = 0x080B_EB1C;
    rt.r[1] = 0x0600_3E00;
    rt.r[2] = 0xC0;
    _ = shared.callAbiPreservingLr(dma.enqueueOrCopyVblank, 0x08027EA3);

    const active_slot = mem.readU16(types.addr.active_cursor_state);
    const ea = mem.entitySlotAddr(mem.entityTableBase(), active_slot);
    const army_id = mem.readU8(ea +% @offsetOf(types.UnitEntity, "army_id"));
    rt.r[0] = 0x080B_EBDC +% ((@as(u32, army_id) -% 1) << 5);
    rt.r[1] = 0x90 << 1;
    rt.r[2] = 0x20;
    _ = shared.callAbiPreservingLr(dma.copyMaskedPaletteAndCommitA, 0x08027EC5);

    {
        rt.r[13] -%= 4;
        defer rt.r[13] +%= 4;
        abi.write32(rt.r[13], 0x91F0);
        rt.r[0] = types.addr.bg2_reach_tilemap_buf;
        rt.r[1] = 0x080B_EC5C;
        rt.r[2] = 0;
        rt.r[3] = 7;
        _ = shared.callAbiPreservingLr(proc.fadeWindowRangeConfigAbi, 0x08027ED5);
    }

    _ = shared.callAbiPreservingLr(proc.bg0OffsetShadowSetAbi, 0x08027ED9);
    _ = shared.callAbiPreservingLr(map.overlay.mapConfigTacticalBlendMode1Abi, 0x08027EDD);

    const cur_day = mem.readU16(types.addr.day_counter);
    var digits: u32 = 1;
    if (cur_day > 9) digits = 2;
    if (cur_day > 99) digits = 3;
    const width_px: u32 = ((digits +% 3) *% 3) << 3;
    const x_start: i32 = @as(i32, @bitCast(0x100 -% width_px)) >> 1;
    mem.writeU16(proc_ptr +% types.ProcSlot.param_20_off, @truncate(@as(u32, @bitCast(x_start))));
}


/// Draw day banner digits and banner BG2 tilemap (`0x08027E40`).
pub fn drawDayBannerDigits() callconv(.c) void {
    if (!abi.enter(0x08027E40)) return;
    if (comptime hal.config.is_native) {
        drawDayBannerDigitsNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x08027F08);
            rt.r[4] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[5], 0x5);
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.modUnsigned32Call(0x08027E55)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(battle.scene_ui.battleUploadPortraitVramSliceAbi, 0x08027E5F)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.divUnsigned32Call(0x08027E6D)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xA);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(battle.scene_ui.battleUploadPortraitVramSliceAbi, 0x08027E7D)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xB);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(battle.scene_ui.battleUploadPortraitVramSliceAbi, 0x08027E85)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xC);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!abi.call(battle.scene_ui.battleUploadPortraitVramSliceAbi, 0x08027E8D)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08027F0C);
            abi.setRegNz(&rt.r[1], 0x98);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08027E99)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08027F10);
            rt.r[1] = abi.read32(0x08027F14);
            abi.setRegNz(&rt.r[2], 0xC0);
            if (!dma.enqueueOrCopyAbiCall(0x08027EA3)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(19);
            rt.r[2] = abi.read32(0x08027F18);
            rt.r[0] = abi.read32(0x08027F1C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1A);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[1] = abi.read32(0x08027F20);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x90);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08027EC5)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08027F24);
            rt.r[1] = abi.read32(0x08027F28);
            rt.r[2] = abi.read32(0x08027F2C);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x7);
            if (!hw.copyTileRectCall(0x08027ED5)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x08027ED9)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(4);
            if (!abi.call(map.overlay.mapConfigTacticalBlendMode1Abi, 0x08027EDD)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[0] = abi.read32(0x08027F08);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x9, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x2);
            continue :blk 16;
        },
        16 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x63, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        17 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x3);
            continue :blk 18;
        },
        18 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x3, true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            abi.write16(rt.r[6] +% 0x20, @truncate(rt.r[0]));
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Destroy child handle at `proc_ptr + 0x18` via `0x08018984` if non-zero (`0x08027F6C`).
pub fn destroyProcChild18IfSetNative(proc_ptr: u32) void {
    const child = mem.readU32(proc_ptr +% types.ProcSlot.data_18_off);
    if (child != 0) {
        rt.r[0] = child;
        _ = shared.callAbiPreservingLr(state.init.stateCreateCoPairAndRefreshAbi, 0x08027F79);
    }
}


/// Destroy child handle at `proc_ptr + 0x18` if set (`0x08027F6C`).
pub fn destroyProcChild18IfSet() callconv(.c) void {
    if (!abi.enter(0x08027F6C)) return;
    if (comptime hal.config.is_native) {
        destroyProcChild18IfSetNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            abi.pushLr();
            rt.r[0] = abi.read32(rt.r[0] +% 0x18);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(state.init.stateCreateCoPairAndRefreshAbi, 0x08027F79)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}


/// Return `1` if `co_status_proc_def` (`0x0828_A910`) is currently active in the proc table (`0x08027F7C`).
pub fn isCoStatusProcActiveNative() u8 {
    rt.r[0] = types.addr.co_status_proc_def;
    _ = shared.callAbiPreservingLr(proc_mod.procFindSlotByScriptDefAbi, 0x08027F85);
    const slot: i8 = @truncate(@as(i32, @bitCast(rt.r[0])));
    return if (slot == -1) 0 else 1;
}


/// Return `1` in `r0` if `co_status_proc_def` is active (`0x08027F7C`).
pub fn isCoStatusProcActive() callconv(.c) void {
    if (!abi.enter(0x08027F7C)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = isCoStatusProcActiveNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            abi.pushLr();
            rt.r[0] = abi.read32(0x08027F94);
            if (!proc_mod.allocProcSlotCall(0x08027F85)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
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
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        else => unreachable,
    }
}


/// Handle D-pad/A/Start input on debug battle settings menu (`map_id`, `weather`, `fog_enabled`) (`0x08027FCC`).
pub fn stepDebugBattleSettingsProcNative() void {
    const input_ptr = mem.readU32(types.addr.ai_input_state_ptr_31b4);
    const pressed = mem.readU16(input_ptr +% 4);
    if ((pressed & 0x9) != 0) {
        rt.r[0] = @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)));
        _ = shared.callAbiPreservingLr(proc.procSlotReleaseAbi, 0x08027FE9);
        return;
    }

    const slot_addr = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)) *% @as(i32, types.proc_slot_stride)));
    if ((pressed & 0x40) != 0) {
        const row = mem.readI16(slot_addr +% types.ProcSlot.timer_1e_off);
        if (row > 0) {
            mem.writeU16(slot_addr +% types.ProcSlot.timer_1e_off, @bitCast(row -% 1));
        }
    }

    const pressed2 = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 4);
    if ((pressed2 & 0x80) != 0) {
        const row = mem.readI16(slot_addr +% types.ProcSlot.timer_1e_off);
        if (row <= 1) {
            mem.writeU16(slot_addr +% types.ProcSlot.timer_1e_off, @bitCast(row +% 1));
        }
    }

    const bounds = types.addr.debug_settings_bounds_table;
    const ui_base = types.addr.battle_ui_state;
    const held1 = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 2);
    if ((held1 & 0x20) != 0) {
        switch (mem.readI16(slot_addr +% types.ProcSlot.timer_1e_off)) {
            0 => {
                const v = mem.readU8(ui_base +% types.BattleUiState.map_id_off);
                if (v > mem.readU16(bounds +% 0)) mem.writeU8(ui_base +% types.BattleUiState.map_id_off, v -% 1);
            },
            1 => {
                const v = mem.readU8(ui_base +% types.BattleUiState.weather_off);
                if (v > mem.readU16(bounds +% 4)) mem.writeU8(ui_base +% types.BattleUiState.weather_off, v -% 1);
            },
            2 => {
                const v = mem.readU8(ui_base +% types.BattleUiState.fog_enabled_off);
                if (v > mem.readU16(bounds +% 8)) mem.writeU8(ui_base +% types.BattleUiState.fog_enabled_off, v -% 1);
            },
            else => {},
        }
    }

    const held2 = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 2);
    if ((held2 & 0x10) != 0) {
        switch (mem.readI16(slot_addr +% types.ProcSlot.timer_1e_off)) {
            0 => {
                const v = mem.readU8(ui_base +% types.BattleUiState.map_id_off);
                if (v < mem.readU16(bounds +% 2)) mem.writeU8(ui_base +% types.BattleUiState.map_id_off, v +% 1);
            },
            1 => {
                const v = mem.readU8(ui_base +% types.BattleUiState.weather_off);
                if (v < mem.readU16(bounds +% 6)) mem.writeU8(ui_base +% types.BattleUiState.weather_off, v +% 1);
            },
            2 => {
                const v = mem.readU8(ui_base +% types.BattleUiState.fog_enabled_off);
                if (v < mem.readU16(bounds +% 0xA)) mem.writeU8(ui_base +% types.BattleUiState.fog_enabled_off, v +% 1);
            },
            else => {},
        }
    }

    const row_u32: u32 = mem.readU16(slot_addr +% types.ProcSlot.timer_1e_off);
    const cursor_y: i32 = @as(i16, @bitCast(@as(u16, @truncate(((row_u32 << 17) +% (0xE0 << 12)) >> 16))));
    rt.r[0] = 8;
    rt.r[1] = @bitCast(cursor_y);
    rt.r[2] = 0x0808_18F4;
    _ = shared.callAbiPreservingLr(proc.fadeStubNoopAbi, 0x08028169);

    rt.r[0] = 0xA;
    rt.r[1] = 0xE;
    rt.r[2] = 0x0808_18F8;
    rt.r[3] = mem.readU8(ui_base +% types.BattleUiState.map_id_off);
    _ = shared.callAbiPreservingLr(proc.fadeStubNoopAbi, 0x08028177);

    const labels = types.addr.debug_settings_label_ptrs;
    rt.r[0] = 0xA;
    rt.r[1] = 0x10;
    rt.r[2] = 0x0808_1904;
    rt.r[3] = mem.readU32(labels +% (@as(u32, mem.readU8(ui_base +% types.BattleUiState.weather_off)) << 2));
    _ = shared.callAbiPreservingLr(proc.fadeStubNoopAbi, 0x0802818F);

    rt.r[0] = 0xA;
    rt.r[1] = 0x12;
    rt.r[2] = 0x0808_190C;
    rt.r[3] = mem.readU32(labels +% (@as(u32, mem.readU8(ui_base +% types.BattleUiState.fog_enabled_off)) << 2));
    _ = shared.callAbiPreservingLr(proc.fadeStubNoopAbi, 0x080281A1);
}


/// Step debug battle settings menu proc (`0x08027FCC`).
pub fn stepDebugBattleSettingsProc() callconv(.c) void {
    if (!abi.enter(0x08027FCC)) return;
    if (comptime hal.config.is_native) {
        stepDebugBattleSettingsProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[1] = abi.read32(0x08027FEC);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[2] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x9);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.r[4] = abi.read32(0x0802806C);
            rt.r[5] = abi.read32(0x08028070);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08027FF0);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            if (!abi.call(proc.procSlotReleaseAbi, 0x08027FE9)) return;
            continue :blk 5;
        },
        3 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[6]));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[6], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[6]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(3);
            continue :blk 9;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            abi.write16(rt.r[1] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 4;
        },
        7 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[6], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[6]));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        10 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.write16(rt.r[1] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 8;
        },
        11 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        14 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x080280AC);
            rt.r[0] = abi.read32(0x080280B0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2C, true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 12;
            }
            continue :blk 19;
        },
        15 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[6]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        16 => {
            abi.fetches(18);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[6]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x1E);
            abi.setRegNz(&rt.r[1], rt.r[0] << 17);
            abi.setRegNz(&rt.r[0], 0xE0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x080281B0);
            abi.setRegNz(&rt.r[0], 0x8);
            if (!abi.call(proc.fadeStubNoopAbi, 0x08028169)) return;
            continue :blk 22;
        },
        17 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        19 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 12;
        },
        20 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        21 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x08028130);
            rt.r[0] = abi.read32(0x08028134);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2C, true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x6);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 16;
            }
            continue :blk 29;
        },
        22 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(0x080281B4);
            rt.r[4] = abi.read32(0x080281AC);
            rt.r[3] = abi.read8(rt.r[4] +% 0x2);
            abi.setRegNz(&rt.r[0], 0xA);
            abi.setRegNz(&rt.r[1], 0xE);
            if (!abi.call(proc.fadeStubNoopAbi, 0x08028177)) return;
            continue :blk 30;
        },
        23 => {
            abi.fetches(3);
            continue :blk 12;
        },
        24 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0802808C);
            rt.r[2] = abi.read32(0x08028090);
            rt.r[1] = abi.read8(rt.r[2] +% 0x2);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_C) {
                continue :blk 12;
            }
            continue :blk 31;
        },
        25 => {
            abi.fetches(3);
            continue :blk 12;
        },
        26 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x080280F0);
            rt.r[2] = abi.read32(0x080280F4);
            rt.r[1] = abi.read8(rt.r[2] +% 0xD);
            rt.r[0] = abi.read16(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_C) {
                continue :blk 12;
            }
            continue :blk 32;
        },
        27 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        28 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        29 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 16;
        },
        30 => {
            abi.fetches(14);
            rt.r[2] = abi.read32(0x080281B8);
            rt.r[5] = abi.read32(0x080281BC);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xA);
            abi.setRegNz(&rt.r[1], 0x10);
            if (!abi.call(proc.fadeStubNoopAbi, 0x0802818F)) return;
            continue :blk 37;
        },
        31 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.write8(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            continue :blk 12;
        },
        32 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.write8(rt.r[2] +% 0xD, @truncate(rt.r[0]));
            continue :blk 12;
        },
        33 => {
            abi.fetches(3);
            continue :blk 16;
        },
        34 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08028110);
            rt.r[2] = abi.read32(0x08028114);
            rt.r[1] = abi.read8(rt.r[2] +% 0x2);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 16;
            }
            continue :blk 38;
        },
        35 => {
            abi.fetches(3);
            continue :blk 16;
        },
        36 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x080281A8);
            rt.r[2] = abi.read32(0x080281AC);
            rt.r[1] = abi.read8(rt.r[2] +% 0xD);
            rt.r[0] = abi.read16(rt.r[0] +% 0xA);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 16;
            }
            continue :blk 39;
        },
        37 => {
            abi.fetches(11);
            rt.r[2] = abi.read32(0x080281C0);
            rt.r[4] = abi.read8(rt.r[4] +% 0xD);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xA);
            abi.setRegNz(&rt.r[1], 0x12);
            if (!abi.call(proc.fadeStubNoopAbi, 0x080281A1)) return;
            continue :blk 9;
        },
        38 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.write8(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            continue :blk 16;
        },
        39 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.write8(rt.r[2] +% 0xD, @truncate(rt.r[0]));
            continue :blk 16;
        },
        else => unreachable,
    }
}


/// Tick debug fog/CO menu proc (`0x080281C4`).
pub fn tickFogDebugMenuProcNative() void {
    const input_ptr = mem.readU32(types.addr.ai_input_state_ptr_31b4);
    const pressed0 = mem.readU16(input_ptr +% 4);
    const battle_ui = types.addr.battle_ui_state;
    if ((pressed0 & 0x9) != 0) {
        const entity_tbl = mem.entityTableBase();
        mem.writeU8(entity_tbl +% 0x83, mem.readU8(battle_ui +% types.BattleUiState.debug_flag_39_off));
        mem.writeU8(entity_tbl +% 0xEB, mem.readU8(battle_ui +% types.BattleUiState.debug_flag_3a_off));
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = shared.callAbiPreservingLr(proc.procSlotFlagsClearBit1Abi, 0x080281F7);
    }

    const pressed1 = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 4);
    if ((pressed1 & 0x100) != 0) {
        const cur_fog = mem.readU8(battle_ui +% types.BattleUiState.fog_enabled_off);
        mem.writeU8(battle_ui +% types.BattleUiState.fog_enabled_off, 1 -% cur_fog);
    }

    const pressed2 = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 4);
    if ((pressed2 & 0x30) != 0) {
        const slot_addr = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)) *% @as(i32, types.proc_slot_stride)));
        const cur38 = mem.readU16(slot_addr +% @offsetOf(types.ProcSlot, "state38"));
        mem.writeU16(slot_addr +% @offsetOf(types.ProcSlot, "state38"), 1 -% cur38);
    }

    const pressed3 = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 4);
    if ((pressed3 & 0xC0) != 0) {
        const slot_addr = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)) *% @as(i32, types.proc_slot_stride)));
        const idx38: i32 = mem.readI16(slot_addr +% @offsetOf(types.ProcSlot, "state38"));
        const flag_addr = @as(u32, @bitCast(@as(i32, @bitCast(battle_ui)) + idx38)) +% types.BattleUiState.debug_flag_39_off;
        mem.writeU8(flag_addr, if (mem.readU8(flag_addr) == 1) 2 else 1);
    }

    rt.r[0] = 8;
    rt.r[1] = 0xD;
    rt.r[2] = if (mem.readU8(battle_ui +% types.BattleUiState.fog_enabled_off) == 1) 0x0808_1914 else 0x0808_1924;
    _ = shared.callAbiPreservingLr(proc.fadeStubNoopAbi, if (mem.readU8(battle_ui +% types.BattleUiState.fog_enabled_off) == 1) 0x0802828F else 0x080282A3);

    rt.r[0] = 0xB;
    rt.r[1] = 0xA;
    rt.r[2] = if (mem.readU8(battle_ui +% types.BattleUiState.debug_flag_39_off) == 1) 0x0808_1938 else 0x0808_193C;
    _ = shared.callAbiPreservingLr(proc.fadeStubNoopAbi, if (mem.readU8(battle_ui +% types.BattleUiState.debug_flag_39_off) == 1) 0x080282B7 else 0x080282CF);

    rt.r[0] = 0x11;
    rt.r[1] = 0xA;
    rt.r[2] = if (mem.readU8(battle_ui +% types.BattleUiState.debug_flag_3a_off) == 1) 0x0808_1940 else 0x0808_193C;
    _ = shared.callAbiPreservingLr(proc.fadeStubNoopAbi, if (mem.readU8(battle_ui +% types.BattleUiState.debug_flag_3a_off) == 1) 0x080282E3 else 0x080282FB);

    rt.r[0] = 0xE;
    rt.r[1] = 0xA;
    rt.r[2] = 0x0808_1944;
    _ = shared.callAbiPreservingLr(proc.fadeStubNoopAbi, 0x08028305);

    const slot_addr2 = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)) *% @as(i32, types.proc_slot_stride)));
    const sel38: i32 = mem.readI16(slot_addr2 +% @offsetOf(types.ProcSlot, "state38"));
    const cur_x: i32 = (((sel38 *% 3) << 17) +% (0xB0 << 12)) >> 16;
    rt.r[0] = @bitCast(cur_x);
    rt.r[1] = 0xB;
    rt.r[2] = 0x0808_1948;
    _ = shared.callAbiPreservingLr(proc.fadeStubNoopAbi, 0x0802832F);

    rt.r[0] = 0xC;
    rt.r[1] = 0x6;
    rt.r[2] = 0x0808_194C;
    _ = shared.callAbiPreservingLr(proc.fadeStubNoopAbi, 0x08028339);
}


/// Step fog debug menu proc (`0x080281C4`).
pub fn tickFogDebugMenuProc() callconv(.c) void {
    if (!abi.enter(0x080281C4)) return;
    if (comptime hal.config.is_native) {
        tickFogDebugMenuProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[4] = abi.read32(0x08028264);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x9);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[3] = abi.read32(0x0802826C);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(19);
            rt.r[3] = abi.read32(0x08028268);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.r[1] = abi.read32(0x0802826C);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x39, true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x83, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xD0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3A, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[0] +% 0x1B, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08028270);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc_mod.clearProcSlotCall(0x080281F7)) return;
            continue :blk 1;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read8(rt.r[3] +% 0xD);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write8(rt.r[3] +% 0xD, @truncate(rt.r[0]));
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x30);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(14);
            rt.r[2] = abi.read32(0x08028274);
            rt.r[0] = abi.read32(0x08028270);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[5]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[2] = abi.read16(rt.r[0] +% 0x38);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.write16(rt.r[0] +% 0x38, @truncate(rt.r[1]));
            continue :blk 6;
        },
        6 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xC0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(18);
            rt.r[2] = abi.read32(0x08028274);
            rt.r[0] = abi.read32(0x08028270);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[4]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[5], 0x38);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[5]));
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x39, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08028290);
            rt.r[0] = abi.read8(rt.r[0] +% 0xD);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x2);
            continue :blk 13;
        },
        10 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 13;
        },
        11 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x08028294);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], 0xD);
            if (!abi.call(proc.fadeStubNoopAbi, 0x0802828F)) return;
            continue :blk 14;
        },
        12 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x080282B8);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], 0xD);
            if (!abi.call(proc.fadeStubNoopAbi, 0x080282A3)) return;
            continue :blk 15;
        },
        13 => {
            abi.fetches(3);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 8;
        },
        14 => {
            abi.fetches(3);
            continue :blk 15;
        },
        15 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x080282BC);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x39, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x080282C0);
            abi.setRegNz(&rt.r[0], 0xB);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!abi.call(proc.fadeStubNoopAbi, 0x080282B7)) return;
            continue :blk 18;
        },
        17 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x080282E4);
            abi.setRegNz(&rt.r[0], 0xB);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!abi.call(proc.fadeStubNoopAbi, 0x080282CF)) return;
            continue :blk 19;
        },
        18 => {
            abi.fetches(3);
            continue :blk 19;
        },
        19 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x080282E8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3A, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        20 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x080282EC);
            abi.setRegNz(&rt.r[0], 0x11);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!abi.call(proc.fadeStubNoopAbi, 0x080282E3)) return;
            continue :blk 22;
        },
        21 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x08028340);
            abi.setRegNz(&rt.r[0], 0x11);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!abi.call(proc.fadeStubNoopAbi, 0x080282FB)) return;
            continue :blk 23;
        },
        22 => {
            abi.fetches(3);
            continue :blk 23;
        },
        23 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x08028344);
            abi.setRegNz(&rt.r[0], 0xE);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!abi.call(proc.fadeStubNoopAbi, 0x08028305)) return;
            continue :blk 24;
        },
        24 => {
            abi.fetches(23);
            rt.r[2] = abi.read32(0x08028348);
            rt.r[0] = abi.read32(0x0802834C);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[4], 0x38);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[4]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 17);
            abi.setRegNz(&rt.r[5], 0xB0);
            abi.setRegNz(&rt.r[5], rt.r[5] << 12);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read32(0x08028350);
            abi.setRegNz(&rt.r[1], 0xB);
            if (!abi.call(proc.fadeStubNoopAbi, 0x0802832F)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x08028354);
            abi.setRegNz(&rt.r[0], 0xC);
            abi.setRegNz(&rt.r[1], 0x6);
            if (!abi.call(proc.fadeStubNoopAbi, 0x08028339)) return;
            continue :blk 26;
        },
        26 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Draw debug unit status text and dismiss on A/Start (`0x08028358`).
pub fn tickUnitDebugStatusProcNative() void {
    rt.r[13] -%= 0x2C;
    defer rt.r[13] +%= 0x2C;

    const stack_buf = rt.r[13];
    rt.r[0] = stack_buf;
    rt.r[1] = 0x0808_1952;
    rt.r[2] = 0x12;
    _ = shared.callAbiPreservingLr(crt.cMemcpy, 0x08028367);

    mem.writeU32(stack_buf +% 0x24, mem.readU32(0x0808_1984));
    mem.writeU32(stack_buf +% 0x28, mem.readU32(0x0808_1988));
    for (0..4) |i| {
        const off: u32 = @intCast(i * 4);
        mem.writeU32(stack_buf +% 0x14 +% off, mem.readU32(0x0808_19C8 +% off));
    }

    const slot_addr = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)) *% @as(i32, types.proc_slot_stride)));
    const idx1 = @as(i32, mem.readI16(slot_addr +% types.ProcSlot.timer_1e_off)) - 1;
    rt.r[0] = 8;
    rt.r[1] = 8;
    rt.r[2] = mem.readU32(@as(u32, @bitCast(@as(i32, @bitCast(stack_buf +% 0x24)) + (idx1 << 2))));
    _ = shared.callAbiPreservingLr(proc.fadeStubNoopAbi, 0x080283A5);

    const slot_addr2 = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)) *% @as(i32, types.proc_slot_stride)));
    const idx2_entry = mem.readI16(@as(u32, @bitCast(@as(i32, @bitCast(stack_buf)) + (@as(i32, mem.readI16(slot_addr2 +% types.ProcSlot.param_20_off)) << 1))));
    rt.r[0] = 8;
    rt.r[1] = 0xA;
    rt.r[2] = mem.readU32(@as(u32, @bitCast(@as(i32, @bitCast(stack_buf +% 0x14)) + (@as(i32, idx2_entry) << 2))));
    _ = shared.callAbiPreservingLr(proc.fadeStubNoopAbi, 0x080283CB);

    const pressed = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 4);
    if ((pressed & 0x9) != 0) {
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = shared.callAbiPreservingLr(proc.procSlotFlagsClearBit1Abi, 0x080283DF);
    }
}


/// Step debug unit status proc (`0x08028358`).
pub fn tickUnitDebugStatusProc() callconv(.c) void {
    if (!abi.enter(0x08028358)) return;
    if (comptime hal.config.is_native) {
        tickUnitDebugStatusProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[13] -%= 0x2C;
            rt.r[1] = abi.read32(0x080283E8);
            rt.r[0] = rt.r[13];
            abi.setRegNz(&rt.r[2], 0x12);
            if (!abi.call(crt.cMemcpy, 0x08028367)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(33);
            rt.r[0] = abi.read32(0x080283EC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[13] +% 0x24, rt.r[0]);
            abi.write32(rt.r[13] +% 0x28, rt.r[1]);
            rt.r[4] = rt.r[13] +% 0x14;
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[0] = abi.read32(0x080283F0);
            legacy_clusters.ldmRegs(0, &.{ 2, 3, 5 });
            legacy_clusters.stmRegs(1, &.{ 2, 3, 5 });
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[5] = abi.read32(0x080283F4);
            rt.r[6] = abi.read32(0x080283F8);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = rt.r[13] +% 0x24;
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], 0x8);
            if (!abi.call(proc.fadeStubNoopAbi, 0x080283A5)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(21);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[3], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[0] +%= rt.r[13];
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[5]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!abi.call(proc.fadeStubNoopAbi, 0x080283CB)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080283FC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x9);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            rt.r[13] +%= 0x2C;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            if (!proc_mod.clearProcSlotCall(0x080283DF)) return;
            continue :blk 4;
        },
        else => unreachable,
    }
}


/// Allocate OAM particle buffer and populate move-range burst sprites (`0x08028E24`).
pub fn initMoveRangeArrowOamProcNative() void {
    rt.r[0] = 0xCC << 3;
    _ = shared.callAbiPreservingLr(proc.winFrameTileApplyAbi, 0x08028E3B);
    const buf_ptr = rt.r[0];
    mem.writeU32(types.addr.move_range_oam_buf_ptr, buf_ptr);

    const slot_addr = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)) *% @as(i32, types.proc_slot_stride)));
    mem.writeU16(slot_addr +% types.ProcSlot.timer_1e_off, 0);
    mem.writeU16(slot_addr +% types.ProcSlot.param_20_off, 0);

    const ws = mem.cameraStateAddr();
    const width: i32 = mem.readU16(ws +% types.CameraState.width_off);
    const height: i32 = mem.readU16(ws +% types.CameraState.height_off);
    const tx_target = mem.readU16(types.addr.unit_move_target);
    const ty_target = mem.readU16(types.addr.unit_move_target +% 2);

    var x: i32 = 0;
    while (x < width) : (x += 1) {
        var y: i32 = 0;
        while (y < height) : (y += 1) {
            const row_ptr = mem.readU32(types.addr.reachability_rows +% (@as(u32, @intCast(y)) << 2));
            const reach_val: i8 = @bitCast(mem.readU8(row_ptr +% @as(u32, @intCast(x))));
            if (reach_val >= 0) {
                const cur_slot = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)) *% @as(i32, types.proc_slot_stride)));
                const count = mem.readI16(cur_slot +% types.ProcSlot.timer_1e_off);
                const entry = buf_ptr +% @as(u32, @bitCast(@as(i32, count) << 3));
                mem.writeU16(entry +% 0, tx_target << 4);
                mem.writeU16(entry +% 2, ty_target << 4);
                mem.writeU16(entry +% 4, @truncate(@as(u32, @bitCast((x - @as(i32, tx_target)) << 1))));
                mem.writeU16(entry +% 6, @truncate(@as(u32, @bitCast((y - @as(i32, ty_target)) << 1))));
                mem.writeU16(cur_slot +% types.ProcSlot.timer_1e_off, @bitCast(count +% 1));
            }
        }
    }
}


/// Initialize move-range OAM burst proc (`0x08028E24`).
pub fn initMoveRangeArrowOamProc() callconv(.c) void {
    if (!abi.enter(0x08028E24)) return;
    if (comptime hal.config.is_native) {
        initMoveRangeArrowOamProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x8;
            rt.r[6] = abi.read32(0x08028F68);
            abi.setRegNz(&rt.r[0], 0xCC);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            if (!abi.call(proc.winFrameTileApplyAbi, 0x08028E3B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(26);
            abi.write32(rt.r[6] +% 0x0, rt.r[0]);
            rt.r[4] = abi.read32(0x08028F6C);
            rt.r[5] = abi.read32(0x08028F70);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write16(rt.r[0] +% 0x1E, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write16(rt.r[0] +% 0x20, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = abi.read32(0x08028F74);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(10);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        3 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.r[10] = rt.r[6];
            continue :blk 4;
        },
        4 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.r[10];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            rt.r[12] = rt.r[3];
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(12);
            rt.r[3] = abi.read32(0x08028F78);
            rt.r[9] = rt.r[3];
            rt.r[6] = rt.r[12];
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[6], 16));
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            rt.r[5] = abi.read32(0x08028F6C);
            rt.r[4] = abi.read32(0x08028F70);
            rt.r[7] = abi.read32(0x08028F7C);
            rt.r[0] = abi.read32(0x08028F68);
            rt.r[8] = rt.r[0];
            continue :blk 7;
        },
        6 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 9);
            rt.r[1] +%= rt.r[12];
            abi.setRegNz(&rt.r[3], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[6] = abi.read32(0x08028F74);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 2;
        },
        7 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], rt.r[3] << 2);
            rt.r[0] +%= rt.r[9];
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(70);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[6], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[6]));
            rt.r[1] = rt.r[8];
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[6] = abi.read16(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[6] << 4);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[6] = abi.read16(rt.r[7] +% 0x2);
            abi.setRegNz(&rt.r[1], rt.r[6] << 4);
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[6], 0x1E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[6]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            rt.r[6] = abi.read16(rt.r[7] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            abi.write16(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[6]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[6], 0x1E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[6]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[2] = abi.read16(rt.r[7] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[3], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write16(rt.r[1] +% 0x6, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[6]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x1E);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write16(rt.r[0] +% 0x1E, @truncate(rt.r[1]));
            continue :blk 9;
        },
        9 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[3] = rt.r[10];
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        else => unreachable,
    }
}


/// Step move-range OAM burst particles and show reachability overlay on frame 8 (`0x08028F94`).
pub fn stepMoveRangeArrowOamProcNative() void {
    const slot_addr = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)) *% @as(i32, types.proc_slot_stride)));
    const timer20 = mem.readU16(slot_addr +% types.ProcSlot.param_20_off);
    if (timer20 == 8) {
        map.cursor_fog.showReachabilityOverlayNative(
            mem.readU16(types.addr.unit_move_target),
            mem.readU16(types.addr.unit_move_target +% 2),
            1,
        );
        rt.r[0] = @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)));
        _ = shared.callAbiPreservingLr(proc.procSlotReleaseAbi, 0x08028FD9);
        return;
    }

    mem.writeU16(slot_addr +% types.ProcSlot.param_20_off, timer20 +% 1);
    const count = mem.readI16(slot_addr +% types.ProcSlot.timer_1e_off);
    if (count > 0x10 or count <= 0) return;
    if (@as(i32, mem.readU16(types.addr.oam_debug_count_2f60)) + 1 > 0x80) return;

    const buf = mem.readU32(types.addr.move_range_oam_buf_ptr);
    const cam = mem.cameraStateAddr();
    const t0 = mem.readU16(0x0808_19D8);
    const t1 = mem.readU16(0x0808_19DA);
    const t2 = mem.readU16(0x0808_19DC);

    var i: i16 = 0;
    while (true) {
        const entry = buf +% @as(u32, @bitCast(@as(i32, i) << 3));
        const nx = mem.readU16(entry +% 0) +% mem.readU16(entry +% 4);
        mem.writeU16(entry +% 0, nx);
        const ny = mem.readU16(entry +% 2) +% mem.readU16(entry +% 6);
        mem.writeU16(entry +% 2, ny);

        const oam_idx = mem.readU16(types.addr.oam_debug_count_2f60);
        const oam_ptr = types.addr.oam_attr_table +% (@as(u32, oam_idx) << 3);
        mem.writeU16(oam_ptr +% 0, t0 +% ((ny -% mem.readU16(cam +% types.CameraState.cam_px_y_off)) & 0xFF));
        mem.writeU16(oam_ptr +% 2, t1 +% ((nx -% mem.readU16(cam +% types.CameraState.cam_px_x_off)) & 0x1FF));
        mem.writeU16(oam_ptr +% 4, t2);
        mem.writeU16(types.addr.oam_debug_count_2f60, oam_idx +% 1);

        i += 1;
        const cur_slot = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)) *% @as(i32, types.proc_slot_stride)));
        const cur_count = mem.readI16(cur_slot +% types.ProcSlot.timer_1e_off);
        if (i >= cur_count) break;
        if (@as(i32, mem.readU16(types.addr.oam_debug_count_2f60)) + 1 > 0x80) break;
    }
}


/// Step move-range OAM burst proc (`0x08028F94`).
pub fn stepMoveRangeArrowOamProc() callconv(.c) void {
    if (!abi.enter(0x08028F94)) return;
    if (comptime hal.config.is_native) {
        stepMoveRangeArrowOamProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(25);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[3] = abi.read32(0x08028FDC);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[1] = abi.read32(0x08028FE0);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[1], true);
            rt.r[5] = abi.read32(0x08028FE4);
            rt.r[2] = abi.read32(0x08028FE8);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x20);
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[2];
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x20, @truncate(rt.r[0]));
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[7]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x10, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08028FEC);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(map.cursor_fog.showReachabilityOverlay, 0x08028FCF)) return;
            continue :blk 5;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(9);
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        5 => {
            abi.fetches(7);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            if (!abi.call(proc.procSlotReleaseAbi, 0x08028FD9)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(7);
            rt.r[2] = rt.r[8];
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x80, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(3);
            continue :blk 4;
        },
        8 => {
            abi.fetches(7);
            rt.r[3] = abi.read32(0x080290B4);
            rt.r[12] = rt.r[3];
            rt.r[6] = abi.read32(0x080290B8);
            rt.r[7] = abi.read16(rt.r[6] +% 0x4);
            rt.r[10] = rt.r[7];
            continue :blk 9;
        },
        9 => {
            abi.fetches(62);
            abi.setRegNz(&rt.r[2], rt.r[1] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.r[1] = rt.r[12];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[5] = abi.read16(rt.r[0] +% 0x0);
            rt.r[7] = abi.read16(rt.r[0] +% 0x4);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[7], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[5] = abi.read16(rt.r[0] +% 0x2);
            rt.r[7] = abi.read16(rt.r[0] +% 0x6);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[7], true);
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[1]));
            rt.r[5] = abi.read32(0x080290BC);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x6);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.r[7] = abi.read16(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[1], true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.r[1] = rt.r[12];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x4);
            rt.cpuSub(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read32(0x080290C0);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[5] = abi.read16(rt.r[6] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.r[7] = rt.r[10];
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[7]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x4, true);
            rt.r[1] = abi.read32(0x080290C4);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[5]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[7] = abi.read32(0x080290C8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[1], rt.r[2] >> 16);
            rt.r[0] = abi.read16(rt.r[0] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(7);
            rt.r[2] = rt.r[8];
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x80, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 4;
        },
        else => unreachable,
    }
}


/// Initialize camera pan proc ramp table in `camera_pan_ramp_buf` (`0x080290EC`).
pub fn initCameraPanProcNative(proc_ptr: u32) void {
    const cam = mem.cameraStateAddr();
    const cam_x = mem.readU16(cam +% types.CameraState.cam_px_x_off);
    const cam_y = mem.readU16(cam +% types.CameraState.cam_px_y_off);
    mem.writeU16(proc_ptr +% types.ProcSlot.timer_1e_off, cam_x);
    mem.writeU16(proc_ptr +% types.ProcSlot.param_20_off, cam_y);

    const dx: i16 = @truncate(@as(i32, mem.readI16(proc_ptr +% types.ProcSlot.param_22_off)) - @as(i32, @as(i16, @bitCast(cam_x))));
    const dy: i16 = @truncate(@as(i32, mem.readI16(proc_ptr +% types.ProcSlot.param_24_off)) - @as(i32, @as(i16, @bitCast(cam_y))));
    mem.writeU16(proc_ptr +% types.ProcSlot.delta_x_26_off, @bitCast(dx));
    mem.writeU16(proc_ptr +% types.ProcSlot.delta_y_28_off, @bitCast(dy));

    const abs_dx: i32 = if (dx >= 0) dx else -@as(i32, dx);
    const abs_dy: i32 = if (dy >= 0) dy else -@as(i32, dy);
    const raw_max: i32 = if (abs_dx > abs_dy) dx else dy;
    const max_dist: i32 = if (raw_max >= 0) raw_max else -raw_max;
    var rem: u16 = @truncate(@as(u32, @bitCast(max_dist)));
    var step_size: u16 = 1;
    mem.writeU16(proc_ptr +% types.ProcSlot.step_2a_off, 0);

    if (@as(i32, rem) - 1 >= 0) {
        while (true) {
            rem -%= step_size;
            const step_idx = mem.readU16(proc_ptr +% types.ProcSlot.step_2a_off);
            mem.writeU8(types.addr.camera_pan_ramp_buf +% step_idx, @truncate(step_size));
            if (step_size <= 7) step_size +%= 1;
            mem.writeU16(proc_ptr +% types.ProcSlot.step_2a_off, step_idx +% 1);
            if (@as(i32, rem) - @as(i32, step_size) < 0) break;
        }
    }

    const final_idx = mem.readU16(proc_ptr +% types.ProcSlot.step_2a_off);
    mem.writeU8(types.addr.camera_pan_ramp_buf +% final_idx, @truncate(rem));
    mem.writeU16(proc_ptr +% types.ProcSlot.accum_2c_off, 0);
}


/// Initialize camera pan proc (`0x080290EC`).
pub fn initCameraPanProc() callconv(.c) void {
    if (!abi.enter(0x080290EC)) return;
    if (comptime hal.config.is_native) {
        initCameraPanProcNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(23);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x08029178);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x4);
            abi.write16(rt.r[2] +% 0x1E, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[1] +% 0x6);
            abi.write16(rt.r[2] +% 0x20, @truncate(rt.r[0]));
            rt.r[3] = abi.read16(rt.r[2] +% 0x22);
            rt.r[4] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(&rt.r[0], rt.r[3], rt.r[4], true);
            abi.write16(rt.r[2] +% 0x26, @truncate(rt.r[0]));
            rt.r[6] = abi.read16(rt.r[2] +% 0x24);
            rt.r[1] = abi.read16(rt.r[1] +% 0x6);
            rt.cpuSub(&rt.r[0], rt.r[6], rt.r[1], true);
            abi.write16(rt.r[2] +% 0x28, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x26);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[3], 0x28);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[4], 0, rt.r[1], true);
            continue :blk 1;
        },
        3 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[3], 0, rt.r[0], true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], rt.r[3], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 8;
        },
        8 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[2] +% 0x2A, @truncate(rt.r[0]));
            rt.cpuSub(&rt.r[0], rt.r[3], 0x1, true);
            rt.r[5] = abi.read32(0x0802917C);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[5], 0x0, true);
            continue :blk 11;
        },
        10 => {
            abi.fetches(10);
            rt.r[1] = abi.read16(rt.r[2] +% 0x2A);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            abi.write16(rt.r[2] +% 0x2C, @truncate(rt.r[1]));
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        11 => {
            abi.fetches(10);
            rt.cpuSub(&rt.r[0], rt.r[3], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.r[6] = abi.read16(rt.r[2] +% 0x2A);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[4], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuSub(null, rt.r[1], 0x7, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            continue :blk 13;
        },
        13 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2A);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[2] +% 0x2A, @truncate(rt.r[0]));
            rt.cpuSub(&rt.r[0], rt.r[3], rt.r[1], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        else => unreachable,
    }
}


/// Step camera pan interpolation toward goal coordinates (`0x08029180`).
pub fn stepCameraPanProcNative(proc_ptr: u32) void {
    const dx = mem.readI16(proc_ptr +% types.ProcSlot.delta_x_26_off);
    const dy = mem.readI16(proc_ptr +% types.ProcSlot.delta_y_28_off);
    const abs_dx: i32 = if (dx >= 0) dx else -@as(i32, dx);
    const abs_dy: i32 = if (dy >= 0) dy else -@as(i32, dy);

    const step_idx = mem.readU16(proc_ptr +% types.ProcSlot.step_2a_off);
    const accum = mem.readU16(proc_ptr +% types.ProcSlot.accum_2c_off) +% mem.readU8(types.addr.camera_pan_ramp_buf +% step_idx);
    mem.writeU16(proc_ptr +% types.ProcSlot.accum_2c_off, accum);

    var px_q16: i32 = 0;
    var py_q16: i32 = 0;
    if (abs_dx > abs_dy) {
        const signed_accum: i32 = if (dx > 0) @as(i32, accum) else if (dx >= 0) 0 else -@as(i32, accum);
        const slope = math.divSigned32(@as(i32, dy) << 16, dx);
        px_q16 = (@as(i32, mem.readI16(proc_ptr +% types.ProcSlot.timer_1e_off)) + signed_accum) << 16;
        py_q16 = (@as(i32, mem.readU16(proc_ptr +% types.ProcSlot.param_20_off)) << 16) +% (signed_accum *% slope);
    } else {
        const signed_accum: i32 = if (dy > 0) @as(i32, accum) else if (dy >= 0) 0 else -@as(i32, accum);
        const slope = math.divSigned32(@as(i32, dx) << 16, dy);
        px_q16 = (@as(i32, mem.readU16(proc_ptr +% types.ProcSlot.timer_1e_off)) << 16) +% (signed_accum *% slope);
        py_q16 = (@as(i32, mem.readI16(proc_ptr +% types.ProcSlot.param_20_off)) + signed_accum) << 16;
    }

    const ws = mem.cameraStateAddr();
    const px: i16 = @truncate((if (px_q16 < 0) px_q16 +% 0xFFFF else px_q16) >> 16);
    const py: i16 = @truncate((if (py_q16 < 0) py_q16 +% 0xFFFF else py_q16) >> 16);
    mem.writeU16(ws +% types.CameraState.cam_px_x_off, @bitCast(px));
    mem.writeU16(ws +% types.CameraState.cam_px_y_off, @bitCast(py));

    const rem_steps = mem.readU16(proc_ptr +% types.ProcSlot.step_2a_off);
    if (rem_steps == 0) {
        mem.writeU16(ws +% types.CameraState.cam_px_x_off, mem.readU16(proc_ptr +% types.ProcSlot.param_22_off));
        mem.writeU16(ws +% types.CameraState.cam_px_y_off, mem.readU16(proc_ptr +% types.ProcSlot.param_24_off));
        rt.r[0] = @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)));
        _ = shared.callAbiPreservingLr(proc.procSlotReleaseAbi, 0x08029269);
        _ = shared.callAbiPreservingLr(turn.phase_ui.turnDecrementRefLockAbi, 0x0802926D);
    } else {
        mem.writeU16(proc_ptr +% types.ProcSlot.step_2a_off, rem_steps -% 1);
    }
    map.cursor_fog.syncCameraScrollRegistersNative();
}


/// Step camera pan proc (`0x08029180`).
pub fn stepCameraPanProc() callconv(.c) void {
    if (!abi.enter(0x08029180)) return;
    if (comptime hal.config.is_native) {
        stepCameraPanProcNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x26);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[0]));
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x28);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            continue :blk 1;
        },
        3 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x080291C0);
            rt.r[3] = abi.read16(rt.r[4] +% 0x2A);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[4] +% 0x2C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[4] +% 0x2C, @truncate(rt.r[0]));
            rt.r[1] = abi.read16(rt.r[4] +% 0x2C);
            abi.setRegNz(&rt.r[2], 0x26);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x0802920C);
            rt.r[1] = abi.read16(rt.r[4] +% 0x2A);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[4] +% 0x2C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.write16(rt.r[4] +% 0x2C, @truncate(rt.r[0]));
            rt.r[1] = abi.read16(rt.r[4] +% 0x2C);
            abi.setRegNz(&rt.r[3], 0x28);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        8 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            continue :blk 12;
        },
        9 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        10 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            continue :blk 14;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[5], 0, rt.r[1], true);
            continue :blk 12;
        },
        12 => {
            abi.fetches(8);
            rt.r[3] = abi.read16(rt.r[4] +% 0x28);
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            abi.setRegNz(&rt.r[2], 0x26);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            if (!math.divSigned32Call(0x080291D3)) return;
            continue :blk 15;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[5], 0, rt.r[1], true);
            continue :blk 14;
        },
        14 => {
            abi.fetches(8);
            rt.r[1] = abi.read16(rt.r[4] +% 0x26);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[2], 0x28);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            if (!math.divSigned32Call(0x0802921F)) return;
            continue :blk 16;
        },
        15 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[3], rt.r[0] << 16);
            rt.r[0] = abi.read16(rt.r[4] +% 0x20);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            continue :blk 17;
        },
        16 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[3] = abi.read16(rt.r[4] +% 0x1E);
            abi.setRegNz(&rt.r[1], rt.r[3] << 16);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            continue :blk 17;
        },
        17 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x08029270);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        18 => {
            abi.fetches(4);
            rt.r[3] = abi.read32(0x08029274);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            continue :blk 19;
        },
        19 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.write16(rt.r[2] +% 0x4, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        20 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x08029274);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 21;
        },
        21 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.write16(rt.r[2] +% 0x6, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[4] +% 0x2A);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        22 => {
            abi.fetches(11);
            rt.r[0] = abi.read16(rt.r[4] +% 0x22);
            abi.write16(rt.r[2] +% 0x4, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[4] +% 0x24);
            abi.write16(rt.r[2] +% 0x6, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08029278);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            if (!abi.call(proc.procSlotReleaseAbi, 0x08029269)) return;
            continue :blk 24;
        },
        23 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x2A, @truncate(rt.r[0]));
            continue :blk 25;
        },
        24 => {
            abi.fetches(4);
            if (!abi.call(turn.phase_ui.turnDecrementRefLockAbi, 0x0802926D)) return;
            continue :blk 26;
        },
        25 => {
            abi.fetches(4);
            if (!abi.call(map.cursor_fog.syncCameraScrollRegisters, 0x08029285)) return;
            continue :blk 27;
        },
        26 => {
            abi.fetches(3);
            continue :blk 25;
        },
        27 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Move cursor to `(tx, ty)` and spawn camera pan proc if cursor lies near/outside viewport margin (`0x0802928C`).
pub fn focusCursorAndPanCameraNative(tx: i16, ty: i16) void {
    map.terrain.setMapCursorTileAndPixelNative(@bitCast(tx), @bitCast(ty));
    const ws = mem.cameraStateAddr();
    const cam_px_x: i32 = mem.readI16(ws +% types.CameraState.cam_px_x_off);
    const cam_px_y: i32 = mem.readI16(ws +% types.CameraState.cam_px_y_off);
    const cam_tx: i16 = @truncate((if (cam_px_x < 0) cam_px_x +% 0xF else cam_px_x) >> 4);
    const cam_ty: i16 = @truncate((if (cam_px_y < 0) cam_px_y +% 0xF else cam_px_y) >> 4);

    var off_x: i16 = 0;
    if (@as(i32, tx) < @as(i32, cam_tx) + 2) {
        if (cam_tx != 0) off_x = -2;
    } else if (@as(i32, tx) > @as(i32, cam_tx) + 0xC) {
        if (@as(i32, cam_tx) + 0xF < @as(i32, mem.readU16(ws +% types.CameraState.width_off))) {
            off_x = -12;
        }
    }

    var off_y: i16 = 0;
    if (@as(i32, ty) < @as(i32, cam_ty) + 2) {
        if (cam_ty != 0) off_y = -2;
    } else if (@as(i32, ty) > @as(i32, cam_ty) + 7) {
        if (@as(i32, cam_ty) + 0xA < @as(i32, mem.readU16(ws +% types.CameraState.height_off))) {
            off_y = -7;
        }
    }

    if (off_x == 0 and off_y == 0) return;

    mem.writeU16(ws +% types.CameraState.flags_10_off, 0);
    var goal_tx: i16 = if (off_x != 0) tx +% off_x else cam_tx;
    var goal_ty: i16 = if (off_y != 0) ty +% off_y else cam_ty;

    rt.r[0] = types.addr.co_power_wait_proc_def;
    rt.r[1] = 0;
    _ = shared.callAbiPreservingLr(proc.procSpawnChildAbi, 0x08029391);
    const pan_proc = rt.r[0];

    if (goal_tx < 0) goal_tx = 0;
    if (goal_ty < 0) goal_ty = 0;
    const ws2 = mem.cameraStateAddr();
    const map_w: i32 = mem.readU16(ws2 +% types.CameraState.width_off);
    const map_h: i32 = mem.readU16(ws2 +% types.CameraState.height_off);
    if (@as(i32, goal_tx) + 0xF > map_w) goal_tx = @truncate(map_w - 0xF);
    if (@as(i32, goal_ty) + 0xA > map_h) goal_ty = @truncate(map_h - 0xA);

    mem.writeU16(pan_proc +% types.ProcSlot.param_22_off, @bitCast(@as(i16, goal_tx *% 16)));
    mem.writeU16(pan_proc +% types.ProcSlot.param_24_off, @bitCast(@as(i16, goal_ty *% 16)));
    _ = shared.callAbiPreservingLr(state_mod.init.stateIncrTurnSubCounterAAbi, 0x080293DB);
}


/// Move cursor to `(i16(r0), i16(r1))` and pan camera if needed (`0x0802928C`).
pub fn focusCursorAndPanCamera() callconv(.c) void {
    if (!abi.enter(0x0802928C)) return;
    if (comptime hal.config.is_native) {
        focusCursorAndPanCameraNative(@bitCast(@as(u16, @truncate(rt.r[0]))), @bitCast(@as(u16, @truncate(rt.r[1]))));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[8] = rt.r[2];
            rt.r[9] = rt.r[2];
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[6], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(map.terrain.setMapCursorTileAndPixel, 0x080292AD)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08029360);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[3], 0x6);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xF, true);
            continue :blk 2;
        },
        4 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xF, true);
            continue :blk 5;
        },
        5 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x2, true);
            rt.r[12] = rt.r[0];
            rt.cpuSub(null, rt.r[4], rt.r[1], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = rt.r[12];
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[1], 16));
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xC, true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x08029364);
            rt.r[8] = rt.r[0];
            continue :blk 7;
        },
        9 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xF, true);
            rt.r[1] = abi.read32(0x08029360);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[2], rt.r[6] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[3], rt.r[1], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(4);
            rt.r[2] = abi.read32(0x08029368);
            rt.r[8] = rt.r[2];
            continue :blk 10;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[7], 16));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x7, true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(4);
            rt.r[3] = abi.read32(0x08029364);
            rt.r[9] = rt.r[3];
            continue :blk 13;
        },
        15 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3, true);
            rt.r[1] = abi.read32(0x08029360);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 17;
        },
        16 => {
            abi.fetches(9);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            rt.r[0] = rt.r[9];
            abi.setRegNz(&rt.r[3], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0802936C);
            rt.r[9] = rt.r[0];
            continue :blk 16;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        19 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08029360);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x10, @truncate(rt.r[0]));
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        20 => {
            abi.fetches(8);
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        21 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            continue :blk 23;
        },
        22 => {
            abi.fetches(4);
            rt.r[1] = rt.r[12];
            abi.setRegNz(&rt.r[5], rt.r[1] >> 16);
            continue :blk 23;
        },
        23 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[3], 16));
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        24 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            continue :blk 26;
        },
        25 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], rt.r[7] >> 16);
            continue :blk 26;
        },
        26 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080293E8);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc_mod.spawnProcCall(0x08029391)) return;
            continue :blk 27;
        },
        27 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        28 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 29;
        },
        29 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        30 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], 0x0);
            continue :blk 31;
        },
        31 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xF, true);
            rt.r[1] = abi.read32(0x080293EC);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        32 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0xF, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            continue :blk 33;
        },
        33 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA, true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        34 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0xA, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            continue :blk 35;
        },
        35 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[5] << 4);
            abi.write16(rt.r[3] +% 0x22, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[6] << 4);
            abi.write16(rt.r[3] +% 0x24, @truncate(rt.r[0]));
            if (!abi.call(state_mod.init.stateIncrTurnSubCounterAAbi, 0x080293DB)) return;
            continue :blk 20;
        },
        else => unreachable,
    }
}


/// Initialize attack target selector proc and count candidate targets (`0x080293F4`).
pub fn initAttackTargetCursorProcNative() void {
    mem.writeU16(types.addr.unload_dir_idx, 0);
    const slot_addr = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)) *% @as(i32, types.proc_slot_stride)));
    mem.writeU16(slot_addr +% types.ProcSlot.timer_1e_off, 0);

    const cand_base = mem.readU32(types.addr.ai_attack_candidates_ptr);
    var cur = cand_base;
    while (mem.readU16(cur) != 0) : (cur +%= 8) {}

    const slot_addr2 = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)) *% @as(i32, types.proc_slot_stride)));
    const count: i32 = @as(i32, @bitCast(cur -% cand_base)) >> 3;
    mem.writeU16(slot_addr2 +% types.ProcSlot.param_20_off, @truncate(@as(u32, @bitCast(count))));

    _ = shared.callAbiPreservingLr(unit.overlay.unitRangeOverlayProcSpawnAbi, 0x08029449);
    _ = sound.playSfxCall(0x77, 0x0802944F);
}


/// Initialize attack target cursor proc (`0x080293F4`).
pub fn initAttackTargetCursorProc() callconv(.c) void {
    if (!abi.enter(0x080293F4)) return;
    if (comptime hal.config.is_native) {
        initAttackTargetCursorProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[2] = abi.read32(0x08029418);
            rt.r[5] = abi.read32(rt.r[2] +% 0x0);
            rt.r[1] = abi.read32(0x0802941C);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[3] = abi.read32(0x08029420);
            rt.r[4] = abi.read32(0x08029424);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write16(rt.r[0] +% 0x1E, @truncate(rt.r[1]));
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x8, true);
            continue :blk 1;
        },
        3 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 3));
            abi.write16(rt.r[1] +% 0x20, @truncate(rt.r[0]));
            if (!abi.call(unit.overlay.unitRangeOverlayProcSpawnAbi, 0x08029449)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x77, 0x0802944F)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Step attack target selector proc (cycle targets, confirm A, cancel B) (`0x08029454`).
pub fn stepAttackTargetSelectProcNative() void {
    rt.r[0] = types.addr.co_power_wait_proc_def;
    _ = shared.callAbiPreservingLr(proc_mod.procFindSlotByScriptDefAbi, 0x0802945D);
    const pan_slot: i8 = @truncate(@as(i32, @bitCast(rt.r[0])));
    if (pan_slot != -1) return;

    rt.r[0] = types.addr.move_range_oam_proc_def;
    _ = shared.callAbiPreservingLr(proc_mod.procFindSlotByScriptDefAbi, 0x08029471);
    const burst_slot: i8 = @truncate(@as(i32, @bitCast(rt.r[0])));
    if (burst_slot != pan_slot) return;

    const input_ptr = mem.readU32(types.addr.ai_input_state_ptr_31b4);
    const pressed = mem.readU16(input_ptr +% 4);
    if ((pressed & 2) != 0) {
        const tx: i16 = @bitCast(mem.readU16(types.addr.unit_move_target));
        const ty: i16 = @bitCast(mem.readU16(types.addr.unit_move_target +% 2));
        mem.writeU16(types.addr.cursor_tile_x, @bitCast(tx));
        mem.writeU16(types.addr.cursor_tile_x +% 2, @bitCast(ty));
        mem.writeU16(types.addr.unload_dir_idx, 0xFFFF);
        rt.r[0] = @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)));
        _ = shared.callAbiPreservingLr(proc.procSlotReleaseAbi, 0x080294A5);
        _ = shared.callAbiPreservingLr(unit.overlay.unitMapOverlayClearForwardAbi, 0x080294A9);
        focusCursorAndPanCameraNative(tx, ty);
        return;
    }

    if ((pressed & 1) != 0) {
        rt.r[0] = 0xF;
        _ = shared.callAbiPreservingLr(state.init.stateLockCutsceneScriptAbi, 0x080294E3);
        if (rt.r[0] == 2) return;
        const slot_addr = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)) *% @as(i32, types.proc_slot_stride)));
        const idx = mem.readI16(slot_addr +% types.ProcSlot.timer_1e_off);
        const cand_ptr = mem.readU32(types.addr.ai_attack_candidates_ptr) +% @as(u32, @bitCast(@as(i32, idx) << 3));
        mem.writeU16(types.addr.unload_dir_idx, mem.readU16(cand_ptr));
        rt.r[0] = @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)));
        _ = shared.callAbiPreservingLr(proc.procSlotReleaseAbi, 0x08029513);
        _ = shared.callAbiPreservingLr(unit.overlay.unitMapOverlayClearForwardAbi, 0x08029517);
        return;
    }

    const slot_addr = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)) *% @as(i32, types.proc_slot_stride)));
    const old_idx = mem.readU16(slot_addr +% types.ProcSlot.timer_1e_off);
    const held = mem.readU16(input_ptr +% 2);
    if ((held & 0x90) != 0) {
        const next_idx = old_idx +% 1;
        mem.writeU16(slot_addr +% types.ProcSlot.timer_1e_off, next_idx);
        if (next_idx == mem.readU16(slot_addr +% types.ProcSlot.param_20_off)) {
            mem.writeU16(slot_addr +% types.ProcSlot.timer_1e_off, 0);
        }
    }
    const held2 = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 2);
    if ((held2 & 0x60) != 0) {
        const cur_idx = mem.readI16(slot_addr +% types.ProcSlot.timer_1e_off);
        if (cur_idx <= 0) {
            mem.writeU16(slot_addr +% types.ProcSlot.timer_1e_off, mem.readU16(slot_addr +% types.ProcSlot.param_20_off));
        }
        mem.writeU16(slot_addr +% types.ProcSlot.timer_1e_off, mem.readU16(slot_addr +% types.ProcSlot.timer_1e_off) -% 1);
    }

    const cur_slot = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)) *% @as(i32, types.proc_slot_stride)));
    const new_idx = mem.readI16(cur_slot +% types.ProcSlot.timer_1e_off);
    if (old_idx != @as(u16, @bitCast(new_idx))) {
        _ = sound.playSfxCall(0x77, 0x080295B3);
    }

    const cand_ptr = mem.readU32(types.addr.ai_attack_candidates_ptr) +% @as(u32, @bitCast(@as(i32, new_idx) << 3));
    const unit_idx = mem.readU16(cand_ptr);
    const uptr = mem.unitRecordAddr(mem.unitListBase(), unit_idx);
    const ux = mem.readU8(uptr +% @offsetOf(types.UnitRecord, "tile_x"));
    const uy = mem.readU8(uptr +% @offsetOf(types.UnitRecord, "tile_y"));
    mem.writeU16(types.addr.cursor_tile_x, ux);
    mem.writeU16(types.addr.cursor_tile_x +% 2, uy);
    focusCursorAndPanCameraNative(ux, uy);

    rt.r[0] = types.addr.co_power_wait_proc_def;
    _ = shared.callAbiPreservingLr(proc_mod.procFindSlotByScriptDefAbi, 0x080295F1);
    if (@as(i8, @truncate(@as(i32, @bitCast(rt.r[0])))) == -1) {
        rt.r[0] = 2;
        _ = shared.callAbiPreservingLr(map.overlay.mapPanCameraTowardsCursorAbi, 0x08029623);
        facade.menus.enableBattleInfoOverlayNative();
    } else {
        _ = shared.callAbiPreservingLr(battle.scene_ui.battleCommitDisplayWindowRegsAbi, 0x08029601);
    }
}


/// Step attack target selection proc (`0x08029454`).
pub fn stepAttackTargetSelectProc() callconv(.c) void {
    if (!abi.enter(0x08029454)) return;
    if (comptime hal.config.is_native) {
        stepAttackTargetSelectProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[0] = abi.read32(0x080294B8);
            if (!proc_mod.allocProcSlotCall(0x0802945D)) return;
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
            abi.fetches(5);
            rt.r[0] = abi.read32(0x080294BC);
            if (!proc_mod.allocProcSlotCall(0x08029471)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[3], rt.r[4], true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        6 => {
            abi.fetches(3);
            continue :blk 5;
        },
        7 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x080294C0);
            rt.r[5] = abi.read32(rt.r[1] +% 0x0);
            rt.r[2] = abi.read16(rt.r[5] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.r[12] = rt.r[1];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(15);
            rt.r[4] = abi.read32(0x080294C4);
            rt.r[1] = abi.read32(0x080294C8);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            abi.write16(rt.r[4] +% 0x2, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x080294CC);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[0] = abi.read32(0x080294D0);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            if (!abi.call(proc.procSlotReleaseAbi, 0x080294A5)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], 0x1);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[2]);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(unit.overlay.unitMapOverlayClearForwardAbi, 0x080294A9)) return;
            continue :blk 13;
        },
        11 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xF);
            if (!abi.call(state.init.stateLockCutsceneScriptAbi, 0x080294E3)) return;
            continue :blk 14;
        },
        12 => {
            abi.fetches(18);
            rt.r[3] = abi.read32(0x08029604);
            rt.r[2] = abi.read32(0x08029608);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[3], true);
            rt.r[7] = abi.read16(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[0], 0x90);
            rt.r[5] = abi.read16(rt.r[5] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[3], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            abi.setRegNz(&rt.r[3], 0x2);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[3]));
            if (!abi.call(focusCursorAndPanCamera, 0x080294B5)) return;
            continue :blk 17;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        15 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x1, true);
            abi.write16(rt.r[1] +% 0x1E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x1E);
            rt.r[1] = abi.read16(rt.r[0] +% 0x20);
            rt.cpuSub(null, rt.r[3], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 20;
        },
        16 => {
            abi.fetches(9);
            rt.r[2] = rt.r[12];
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x60);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        17 => {
            abi.fetches(3);
            continue :blk 5;
        },
        18 => {
            abi.fetches(3);
            continue :blk 5;
        },
        19 => {
            abi.fetches(23);
            rt.r[4] = abi.read32(0x08029518);
            rt.r[2] = abi.read32(0x0802951C);
            rt.r[3] = abi.read32(0x08029520);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.r[1] = abi.read32(0x08029524);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[2]));
            if (!abi.call(proc.procSlotReleaseAbi, 0x08029513)) return;
            continue :blk 23;
        },
        20 => {
            abi.fetches(3);
            abi.write16(rt.r[0] +% 0x1E, @truncate(rt.r[4]));
            continue :blk 16;
        },
        21 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[3]));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[2], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        22 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x1E);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        23 => {
            abi.fetches(4);
            if (!abi.call(unit.overlay.unitMapOverlayClearForwardAbi, 0x08029517)) return;
            continue :blk 28;
        },
        24 => {
            abi.fetches(4);
            rt.r[0] = abi.read16(rt.r[1] +% 0x20);
            abi.write16(rt.r[1] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 25;
        },
        25 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[3]));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x1E);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 22;
        },
        26 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x77, 0x080295B3)) return;
            continue :blk 27;
        },
        27 => {
            abi.fetches(30);
            rt.r[2] = abi.read32(0x0802960C);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[3], 0x1E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            rt.r[0] = abi.read32(0x08029610);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read32(0x08029614);
            rt.r[0] = abi.read8(rt.r[1] +% 0x2);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[1] +% 0x3);
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[1] +% 0x2);
            rt.r[1] = abi.read8(rt.r[1] +% 0x3);
            if (!abi.call(focusCursorAndPanCamera, 0x080295EB)) return;
            continue :blk 29;
        },
        28 => {
            abi.fetches(3);
            continue :blk 5;
        },
        29 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08029618);
            if (!proc_mod.allocProcSlotCall(0x080295F1)) return;
            continue :blk 30;
        },
        30 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        31 => {
            abi.fetches(4);
            if (!abi.call(battle.scene_ui.battleCommitDisplayWindowRegsAbi, 0x08029601)) return;
            continue :blk 33;
        },
        32 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x2);
            if (!abi.call(map.overlay.mapPanCameraTowardsCursorAbi, 0x08029623)) return;
            continue :blk 34;
        },
        33 => {
            abi.fetches(3);
            continue :blk 5;
        },
        34 => {
            abi.fetches(4);
            if (!abi.call(facade.menus.enableBattleInfoOverlay, 0x08029627)) return;
            continue :blk 5;
        },
        else => unreachable,
    }
}


/// Step free-target cursor selection proc (silently confirm/cancel) (`0x080296C0`).
pub fn stepFreeTargetSelectProcNative() void {
    map.cursor_fog.stepCameraTargetTowardsGoalNative();
    map.cursor_fog.stepPathDpadCursorNative();
    map.cursor_fog.updateCameraFollowCursorNative();

    const can_select = unit.actions.canSelectFreeTargetTileNative();
    if (can_select) {
        rt.r[0] = 2;
        _ = shared.callAbiPreservingLr(map.overlay.mapPanCameraTowardsCursorAbi, 0x080296DF);
        const pressed = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 4);
        if ((pressed & 1) != 0) {
            rt.r[0] = @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)));
            _ = shared.callAbiPreservingLr(proc.procSlotReleaseAbi, 0x080296F7);
            const cx = mem.readU16(types.addr.cursor_tile_x);
            const cy = mem.readU16(types.addr.cursor_tile_x +% 2);
            mem.writeU16(types.addr.free_target_cursor_tile, cx);
            mem.writeU16(types.addr.free_target_cursor_tile +% 2, cy);
            const ws = mem.cameraStateAddr();
            const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, cy))) +% cx;
            const occ = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_occupancy_layer_off, cell));
            mem.writeU16(types.addr.unload_dir_idx, occ);
            _ = shared.callAbiPreservingLr(unit.overlay.unitMapOverlayClearForwardAbi, 0x08029727);
            return;
        }
    } else {
        rt.r[0] = 1;
        _ = shared.callAbiPreservingLr(map.overlay.mapPanCameraTowardsCursorAbi, 0x0802974F);
    }

    const pressed_b = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 4);
    if ((pressed_b & 2) != 0) {
        mem.writeU16(types.addr.cursor_tile_x, mem.readU16(types.addr.unit_move_target));
        mem.writeU16(types.addr.cursor_tile_x +% 2, mem.readU16(types.addr.unit_move_target +% 2));
        mem.writeU16(types.addr.unload_dir_idx, 0xFFFF);
        rt.r[0] = @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)));
        _ = shared.callAbiPreservingLr(proc.procSlotReleaseAbi, 0x0802977D);
        _ = shared.callAbiPreservingLr(unit.overlay.unitMapOverlayClearForwardAbi, 0x08029781);
    }
}


/// Step free target selection proc (`0x080296C0`).
pub fn stepFreeTargetSelectProc() callconv(.c) void {
    if (!abi.enter(0x080296C0)) return;
    if (comptime hal.config.is_native) {
        stepFreeTargetSelectProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            if (!abi.call(map.cursor_fog.stepCameraTargetTowardsGoal, 0x080296C7)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(map.cursor_fog.stepPathDpadCursor, 0x080296CB)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(map.cursor_fog.updateCameraFollowCursor, 0x080296CF)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(unit.actions.canSelectFreeTargetTile, 0x080296D3)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            if (!abi.call(map.overlay.mapPanCameraTowardsCursorAbi, 0x0802974F)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x2);
            if (!abi.call(map.overlay.mapPanCameraTowardsCursorAbi, 0x080296DF)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08029788);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08029728);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(18);
            rt.r[2] = abi.read32(0x0802978C);
            rt.r[1] = abi.read32(0x08029790);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08029794);
            abi.setRegNz(&rt.r[5], 0x1);
            rt.cpuSub(&rt.r[5], 0, rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08029798);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            if (!abi.call(proc.procSlotReleaseAbi, 0x0802977D)) return;
            continue :blk 12;
        },
        10 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        11 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0802972C);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            if (!abi.call(proc.procSlotReleaseAbi, 0x080296F7)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(4);
            if (!abi.call(unit.overlay.unitMapOverlayClearForwardAbi, 0x08029781)) return;
            continue :blk 10;
        },
        13 => {
            abi.fetches(26);
            rt.r[1] = abi.read32(0x08029730);
            rt.r[3] = abi.read32(0x08029734);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[3] +% 0x2);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            rt.r[4] = abi.read32(0x08029738);
            rt.r[0] = abi.read32(0x0802973C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[5] = abi.read16(rt.r[3] +% 0x2);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[5] = abi.read32(0x08029740);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[2] = abi.read32(0x08029744);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(unit.overlay.unitMapOverlayClearForwardAbi, 0x08029727)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(3);
            continue :blk 10;
        },
        else => unreachable,
    }
}


/// Return true if tile `(tx, ty)` lies inside the visible 15x10 camera viewport (`0x0802A104`).
pub fn isTileInViewportNative(tx: i32, ty: i32) bool {
    const cam = mem.cameraStateAddr();
    const cam_tx: i32 = @as(i32, mem.readI16(cam +% types.CameraState.cam_px_x_off)) >> 4;
    if (tx < cam_tx) return false;
    const cam_ty: i32 = @as(i32, mem.readI16(cam +% types.CameraState.cam_px_y_off)) >> 4;
    if (ty < cam_ty) return false;
    if (tx > cam_tx + 0xE) return false;
    return ty <= cam_ty + 0x9;
}


/// Return `1` in `r0` if tile `(i32(r0), i32(r1))` is in camera viewport (`0x0802A104`).
pub fn isTileInViewport() callconv(.c) void {
    if (!abi.enter(0x0802A104)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(isTileInViewportNative(@bitCast(rt.r[0]), @bitCast(rt.r[1])));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x0802A134);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[0], 20));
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
            abi.fetches(7);
            rt.r[2] = abi.read16(rt.r[2] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 20));
            rt.cpuSub(null, rt.r[1], rt.r[2], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        4 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xE, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x9, true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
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


/// Advance cargo unload direction selection to next valid clockwise direction (`0x0802979C`).
pub fn cycleUnloadDirNextNative() void {
    const slot_init = mem.readI16(types.addr.active_proc_idx);
    const proc_init = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, slot_init) *% @as(i32, types.proc_slot_stride)));
    const orig_dir: u8 = @truncate(mem.readU16(proc_init +% 0x20));

    var final_dir: i16 = undefined;
    while (true) {
        const slot = mem.readI16(types.addr.active_proc_idx);
        const proc_ptr = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, slot) *% @as(i32, types.proc_slot_stride)));
        const next_dir: u16 = (mem.readU16(proc_ptr +% 0x20) +% 1) & 3;
        mem.writeU16(proc_ptr +% 0x20, next_dir);

        const check_slot = mem.readI16(types.addr.active_proc_idx);
        const check_proc = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, check_slot) *% @as(i32, types.proc_slot_stride)));
        const mask = mem.readI16(check_proc +% 0x1E);
        final_dir = mem.readI16(check_proc +% 0x20);
        const dir_bit: i8 = @bitCast(mem.readU8(types.addr.unload_dir_table_aad4 +% @as(u32, @bitCast(@as(i32, final_dir) *% 5))));
        if ((@as(i32, mask) & @as(i32, dir_bit)) != 0) break;
    }

    if (@as(i32, orig_dir) != @as(i32, final_dir)) {
        rt.r[0] = 0x6A;
        _ = shared.callAbiPreservingLr(sound.playSignedSfxAbi, 0x080297FF);
    }
}


/// Cycle cargo unload direction forward (`0x0802979C`).
pub fn cycleUnloadDirNext() callconv(.c) void {
    if (!abi.enter(0x0802979C)) return;
    if (comptime hal.config.is_native) {
        cycleUnloadDirNextNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[2] = abi.read32(0x08029804);
            rt.r[3] = abi.read32(0x08029808);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x20);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.r[6] = abi.read32(0x0802980C);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(32);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x20);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[2], 0x3);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.write16(rt.r[0] +% 0x20, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[7]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[2], 0x1E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            abi.setRegNz(&rt.r[7], 0x20);
            rt.r[2] = rt.sext16(abi.read16(rt.r[0] +% rt.r[7]));
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], rt.r[2], true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x6A, 0x080297FF)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Advance cargo unload direction selection to previous valid counter-clockwise direction (`0x08029810`).
pub fn cycleUnloadDirPrevNative() void {
    const slot_init = mem.readI16(types.addr.active_proc_idx);
    const proc_init = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, slot_init) *% @as(i32, types.proc_slot_stride)));
    const orig_dir: u8 = @truncate(mem.readU16(proc_init +% 0x20));

    var final_dir: i16 = undefined;
    while (true) {
        const slot = mem.readI16(types.addr.active_proc_idx);
        const proc_ptr = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, slot) *% @as(i32, types.proc_slot_stride)));
        const prev_dir: u16 = (mem.readU16(proc_ptr +% 0x20) -% 1) & 3;
        mem.writeU16(proc_ptr +% 0x20, prev_dir);

        const check_slot = mem.readI16(types.addr.active_proc_idx);
        const check_proc = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, check_slot) *% @as(i32, types.proc_slot_stride)));
        const mask = mem.readI16(check_proc +% 0x1E);
        final_dir = mem.readI16(check_proc +% 0x20);
        const dir_bit: i8 = @bitCast(mem.readU8(types.addr.unload_dir_table_aad4 +% @as(u32, @bitCast(@as(i32, final_dir) *% 5))));
        if ((@as(i32, mask) & @as(i32, dir_bit)) != 0) break;
    }

    if (@as(i32, orig_dir) != @as(i32, final_dir)) {
        rt.r[0] = 0x6A;
        _ = shared.callAbiPreservingLr(sound.playSignedSfxAbi, 0x08029873);
    }
}


/// Cycle cargo unload direction backward (`0x08029810`).
pub fn cycleUnloadDirPrev() callconv(.c) void {
    if (!abi.enter(0x08029810)) return;
    if (comptime hal.config.is_native) {
        cycleUnloadDirPrevNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[2] = abi.read32(0x08029878);
            rt.r[3] = abi.read32(0x0802987C);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x20);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.r[6] = abi.read32(0x08029880);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(32);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x20);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[2], 0x3);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.write16(rt.r[0] +% 0x20, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[7]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[2], 0x1E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            abi.setRegNz(&rt.r[7], 0x20);
            rt.r[2] = rt.sext16(abi.read16(rt.r[0] +% rt.r[7]));
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], rt.r[2], true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x6A, 0x08029873)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Initialize cargo unload direction selection proc (`0x08029884`).
pub fn initCargoUnloadDirProcNative() void {
    const tx = mem.readI16(types.addr.unit_move_target);
    const ty = mem.readI16(types.addr.unit_move_target +% 2);
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    const slot_0 = mem.readI16(types.addr.active_proc_idx);
    const proc_0 = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, slot_0) *% @as(i32, types.proc_slot_stride)));
    const cargo_slot = mem.readI16(proc_0 +% 0x22);
    const cargo_unit_idx = mem.readU8(active_unit +% 7 +% @as(u32, @bitCast(@as(i32, cargo_slot))));
    const mask = map.terrain.getCargoUnloadDirectionMaskNative(tx, ty, cargo_unit_idx);

    const slot_1 = mem.readI16(types.addr.active_proc_idx);
    const proc_1 = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, slot_1) *% @as(i32, types.proc_slot_stride)));
    mem.writeU16(proc_1 +% 0x1E, mask);
    mem.writeU16(proc_1 +% 0x20, 3);
    mem.writeU16(proc_1 +% 0x24, 0);

    if (mem.readU8(types.addr.battle_ui_state +% 0x32) != 0) {
        _ = shared.callAbiPreservingLr(turn.missions.commitUnitMoveActionPacket, 0x080298EF);
    }
    cycleUnloadDirNextNative();
}


/// Init cargo unload direction proc (`0x08029884`).
pub fn initCargoUnloadDirProc() callconv(.c) void {
    if (!abi.enter(0x08029884)) return;
    if (comptime hal.config.is_native) {
        initCargoUnloadDirProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(23);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[1] = abi.read32(0x080298F8);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            rt.r[2] = abi.read32(0x080298FC);
            rt.r[4] = abi.read32(rt.r[2] +% 0x0);
            rt.r[6] = abi.read32(0x08029900);
            rt.r[5] = abi.read32(0x08029904);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[3] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 5);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[6], true);
            abi.setRegNz(&rt.r[3], 0x22);
            rt.r[2] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x7, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[2], true);
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            if (!abi.call(map.terrain.getCargoUnloadDirectionMask, 0x080298AF)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(32);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[2] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write16(rt.r[1] +% 0x1E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[1], 0x3);
            abi.write16(rt.r[0] +% 0x20, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.write16(rt.r[0] +% 0x24, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(0x08029908);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(cycleUnloadDirNext, 0x080298F3)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(turn.missions.commitUnitMoveActionPacket, 0x080298EF)) return;
            continue :blk 2;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Step cargo unload direction selection proc (`0x0802990C`).
pub fn stepCargoUnloadDirProcNative() void {
    const input_ptr_0 = mem.readU32(types.addr.ai_input_state_ptr_31b4);
    if ((mem.readU16(input_ptr_0 +% 2) & 0x50) != 0) {
        cycleUnloadDirNextNative();
    } else if ((mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 2) & 0xA0) != 0) {
        cycleUnloadDirPrevNative();
    }

    const slot = mem.readI16(types.addr.active_proc_idx);
    const proc_ptr = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, slot) *% @as(i32, types.proc_slot_stride)));
    const dir_idx = mem.readI16(proc_ptr +% 0x20);
    const dir_off: u32 = @bitCast(@as(i32, dir_idx) *% 5);
    const dx: i32 = @as(i8, @bitCast(mem.readU8(types.addr.unload_dir_table_aad4 +% dir_off +% 1)));
    const dy: i32 = @as(i8, @bitCast(mem.readU8(types.addr.unload_dir_table_aad4 +% dir_off +% 2)));
    const target_x: i32 = mem.readU16(types.addr.unit_move_target);
    const target_y: i32 = mem.readU16(types.addr.unit_move_target +% 2);
    mem.writeU16(types.addr.cursor_tile_x, @truncate(@as(u32, @bitCast(target_x +% dx))));
    mem.writeU16(types.addr.cursor_tile_x +% 2, @truncate(@as(u32, @bitCast(target_y +% dy))));

    rt.r[0] = 1;
    _ = shared.callAbiPreservingLr(map.overlay.mapPanCameraTowardsCursorAbi, 0x0802999B);

    const btn = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 4);
    if ((btn & 0x2) != 0) {
        rt.r[0] = @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)));
        _ = shared.callAbiPreservingLr(proc.procSlotReleaseAbi, 0x080299B1);
        _ = shared.callAbiPreservingLr(turn.phase_ui.turnDecrementRefLockAbi, 0x080299B5);
        _ = shared.callAbiPreservingLr(battle.preview.openUnitActionMenu, 0x080299B9);
        mem.writeU16(types.addr.cursor_tile_x, mem.readU16(types.addr.unit_move_origin));
        mem.writeU16(types.addr.cursor_tile_x +% 2, mem.readU16(types.addr.unit_move_origin +% 2));
        return;
    }

    if ((btn & 0x1) == 0) return;

    const confirm_slot = mem.readI16(types.addr.active_proc_idx);
    const confirm_proc = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, confirm_slot) *% @as(i32, types.proc_slot_stride)));
    const chosen_dir: u16 = mem.readU16(confirm_proc +% 0x20);
    mem.writeU16(types.addr.unload_dir_idx, chosen_dir);

    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    const cargo_slot = mem.readI16(confirm_proc +% 0x22);
    const cargo_unit_idx = mem.readU8(active_unit +% 7 +% @as(u32, @bitCast(@as(i32, cargo_slot))));
    const cargo_rec_ptr = mem.unitRecordAddr(mem.unitListBase(), cargo_unit_idx);

    const ui_slot = mem.readU8(types.addr.action_cursor_slot_0070);
    mem.writeU8(types.addr.action_selected_dir_pair +% ui_slot, @truncate(chosen_dir +% 1));

    const chosen_dir_off: u32 = @bitCast(@as(i32, @as(i16, @bitCast(chosen_dir))) *% 5);
    mem.writeU8(types.addr.path_step_buf, mem.readU8(types.addr.unload_dir_table_aad4 +% chosen_dir_off +% 3));
    mem.writeU8(types.addr.path_step_buf +% 1, mem.readU8(types.addr.unload_dir_table_aad4 +% chosen_dir_off +% 4));

    rt.r[0] = @bitCast(@as(i32, mem.readI16(types.addr.cursor_tile_x)));
    rt.r[1] = @bitCast(@as(i32, mem.readI16(types.addr.cursor_tile_x +% 2)));
    rt.r[2] = types.addr.path_step_buf;
    rt.r[3] = 0xFFFF_FFFF;
    _ = shared.callAbiPreservingLr(battle.preview.validateAndTruncatePath, 0x08029A81);
    if (@as(u8, @truncate(rt.r[0])) == 1) {
        const update_slot = mem.readI16(types.addr.active_proc_idx);
        const update_proc = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, update_slot) *% @as(i32, types.proc_slot_stride)));
        mem.writeU16(update_proc +% 0x24, 1);
        mem.writeU8(types.addr.action_selected_dir_pair +% ui_slot, 5);
    }

    const active_u = mem.readU32(types.addr.active_unit_ptr);
    const list_base = mem.unitListBase();
    const diff: i32 = @bitCast(active_u -% list_base);
    const div12_hi: i32 = -%(diff *% @as(i32, 0x5555_5555));
    const unit_idx_est: u32 = @bitCast(div12_hi >> 2);
    const army_idx: u32 = (unit_idx_est & 0xC0) >> 6;

    rt.r[13] -%= 4;
    defer rt.r[13] +%= 4;
    mem.writeU32(rt.r[13], types.addr.path_step_buf);
    rt.r[0] = mem.readU16(types.addr.cursor_tile_x);
    rt.r[1] = mem.readU16(types.addr.cursor_tile_x +% 2);
    rt.r[2] = army_idx;
    rt.r[3] = mem.readU8(cargo_rec_ptr);
    _ = shared.callAbiPreservingLr(turn.missions.spawnAndBindUnitMapAnimSlot, 0x08029AD3);

    rt.r[0] = mem.readU8(types.addr.active_proc_idx);
    _ = shared.callAbiPreservingLr(proc.procSlotFlagsClearBit1Abi, 0x08029AD9);
    unit.actions.playFootUnitUnloadSfxNative(mem.readU8(cargo_rec_ptr));
}


/// Step cargo unload direction proc (`0x0802990C`).
pub fn stepCargoUnloadDirProc() callconv(.c) void {
    if (!abi.enter(0x0802990C)) return;
    if (comptime hal.config.is_native) {
        stepCargoUnloadDirProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x8;
            rt.r[7] = abi.read32(0x080299C4);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x50);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xA0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(cycleUnloadDirNext, 0x0802992B)) return;
            continue :blk 1;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(cycleUnloadDirPrev, 0x0802993B)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(50);
            rt.r[6] = abi.read32(0x080299C8);
            rt.r[0] = abi.read32(0x080299CC);
            rt.r[8] = rt.r[0];
            rt.r[3] = abi.read32(0x080299D0);
            rt.r[4] = abi.read32(0x080299D4);
            rt.r[5] = abi.read32(0x080299D8);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.r[1] = rt.r[8];
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.r[1] = rt.r[8];
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[6] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write32(rt.r[13] +% 0x4, rt.r[3]);
            if (!abi.call(map.overlay.mapPanCameraTowardsCursorAbi, 0x0802999B)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[3] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            if (!abi.call(proc.procSlotReleaseAbi, 0x080299B1)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(4);
            if (!abi.call(turn.phase_ui.turnDecrementRefLockAbi, 0x080299B5)) return;
            continue :blk 11;
        },
        9 => {
            abi.fetches(78);
            rt.r[2] = abi.read32(0x08029AF0);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[6]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x20);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08029AF4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 5);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            abi.setRegNz(&rt.r[6], 0x22);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[6]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x7, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[6] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[6] = abi.read32(0x08029AF8);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(0x08029AFC);
            rt.r[10] = rt.r[0];
            rt.r[1] = abi.read32(0x08029B00);
            rt.r[9] = rt.r[1];
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.r[1] +%= rt.r[10];
            rt.r[0] = abi.read16(rt.r[2] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[6] = abi.read32(0x08029B04);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[6] +% 0x1, @truncate(rt.r[0]));
            rt.r[3] = rt.r[8];
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            abi.setRegNz(&rt.r[2], 0x2);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[2]));
            abi.setRegNz(&rt.r[3], 0x1);
            rt.cpuSub(&rt.r[3], 0, rt.r[3], true);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            if (!abi.call(battle.preview.validateAndTruncatePath, 0x08029A81)) return;
            continue :blk 12;
        },
        10 => {
            abi.fetches(10);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        11 => {
            abi.fetches(4);
            if (!abi.call(battle.preview.openUnitActionMenu, 0x080299B9)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x080299DC);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            abi.write16(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            abi.write16(rt.r[6] +% 0x2, @truncate(rt.r[0]));
            continue :blk 10;
        },
        14 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write16(rt.r[0] +% 0x24, @truncate(rt.r[2]));
            rt.r[4] = rt.r[9];
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            rt.r[1] +%= rt.r[10];
            abi.setRegNz(&rt.r[0], 0x5);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 15;
        },
        15 => {
            abi.fetches(27);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            rt.r[2] = abi.read32(0x08029AF4);
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            rt.r[4] = abi.read32(0x08029AF8);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuSub(&rt.r[3], rt.r[3], rt.r[2], true);
            abi.setRegNz(&rt.r[2], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[3], rt.r[2] << 4);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[3], rt.r[2] << 8);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[3], rt.r[2] << 16);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 2));
            abi.setRegNz(&rt.r[3], 0xC0);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[3]);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 6);
            rt.r[3] = abi.read8(rt.r[7] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            if (!abi.call(turn.missions.spawnAndBindUnitMapAnimSlot, 0x08029AD3)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            if (!proc_mod.clearProcSlotCall(0x08029AD9)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[7] +% 0x0);
            if (!abi.call(unit.actions.playFootUnitUnloadSfx, 0x08029ADF)) return;
            continue :blk 10;
        },
        else => unreachable,
    }
}


/// Initialize funds-delta tick proc, panning camera and computing per-frame step (`0x08029F34`).
pub fn initFundsDeltaTickProcNative(proc_ptr: u32) void {
    const tx = mem.readI16(proc_ptr +% 0x20);
    const ty = mem.readI16(proc_ptr +% 0x22);
    focusCursorAndPanCameraNative(tx, ty);

    const delta = mem.readI32(proc_ptr +% 0x24);
    const step: u32 = if (delta <= 999) blk: {
        const s: u32 = @bitCast(delta >> 4);
        break :blk if (s == 0) 1 else s;
    } else 0x32;
    mem.writeU32(proc_ptr +% 0x2C, step);

    rt.r[0] = 0x6B;
    _ = shared.callAbiPreservingLr(sound.playSignedSfxAbi, 0x08029F67);
}


/// Init funds delta tick proc (`0x08029F34`).
pub fn initFundsDeltaTickProc() callconv(.c) void {
    if (!abi.enter(0x08029F34)) return;
    if (comptime hal.config.is_native) {
        initFundsDeltaTickProcNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            abi.setRegNz(&rt.r[2], 0x22);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            if (!abi.call(focusCursorAndPanCamera, 0x08029F45)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[4] +% 0x24);
            rt.r[0] = abi.read32(0x08029F50);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[1], 4));
            abi.write32(rt.r[4] +% 0x2C, rt.r[0]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x32);
            continue :blk 6;
        },
        4 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x6B, 0x08029F67)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(3);
            abi.write32(rt.r[4] +% 0x2C, rt.r[0]);
            continue :blk 5;
        },
        7 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Step per-frame army funds decrement tick proc (`0x08029F84`).
pub fn stepFundsDeltaTickProcNative(proc_ptr: u32) void {
    const step = mem.readU32(proc_ptr +% 0x2C);
    const rem = mem.readI32(proc_ptr +% 0x24) -% @as(i32, @bitCast(step));
    mem.writeU32(proc_ptr +% 0x24, @bitCast(rem));

    const apply_to_army = mem.readU8(proc_ptr +% 0x30);
    if (rem <= 0) {
        if (apply_to_army == 1) {
            const army_slot = mem.readU16(types.addr.active_cursor_state);
            const rec_base = mem.readU32(types.addr.entity_table_ptr) +% (@as(u32, army_slot) *% 0x68);
            mem.writeU32(rec_base, mem.readU32(proc_ptr +% 0x28));
        }
        _ = shared.callAbiPreservingLr(unit.overlay.unitCursorProcKillAbi, 0x08029FDD);
        rt.r[0] = @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)));
        _ = shared.callAbiPreservingLr(proc.procSlotReleaseAbi, 0x08029FE7);
        rt.r[0] = 0x6C;
        _ = shared.callAbiPreservingLr(sound.playSignedSfxAbi, 0x08029FED);
    } else if (apply_to_army == 1) {
        const army_slot = mem.readU16(types.addr.active_cursor_state);
        const rec_base = mem.readU32(types.addr.entity_table_ptr) +% (@as(u32, army_slot) *% 0x68);
        mem.writeU32(rec_base, mem.readU32(rec_base) -% step);
    }
}


/// Step funds delta tick proc (`0x08029F84`).
pub fn stepFundsDeltaTickProc() callconv(.c) void {
    if (!abi.enter(0x08029F84)) return;
    if (comptime hal.config.is_native) {
        stepFundsDeltaTickProcNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[3] +% 0x24);
            rt.r[4] = abi.read32(rt.r[3] +% 0x2C);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write32(rt.r[3] +% 0x24, rt.r[0]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(11);
            rt.r[2] = abi.read32(0x08029FF4);
            rt.r[0] = abi.read32(0x08029FF8);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[3] +% 0x28);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(unit.overlay.unitCursorProcKillAbi, 0x08029FDD)) return;
            continue :blk 7;
        },
        5 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(0x08029FB4);
            rt.r[0] = abi.read32(0x08029FB8);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        7 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08029FFC);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            if (!abi.call(proc.procSlotReleaseAbi, 0x08029FE7)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x6C, 0x08029FED)) return;
            continue :blk 6;
        },
        else => unreachable,
    }
}


/// Spawn a funds-delta tick proc targeting tile `(tx, ty)` (`0x0802A000`).
pub fn spawnFundsDeltaTickProcNative(tx: u16, ty: u16, delta: u32, apply_to_army: u8) void {
    rt.r[0] = types.addr.funds_delta_tick_proc_def;
    rt.r[1] = 0;
    _ = shared.callAbiPreservingLr(proc.procSpawnChildAbi, 0x0802A013);
    const proc_ptr = rt.r[0];

    mem.writeU32(proc_ptr +% 0x24, delta);
    const army_slot = mem.readU16(types.addr.active_cursor_state);
    const rec_base = mem.readU32(types.addr.entity_table_ptr) +% (@as(u32, army_slot) *% 0x68);
    mem.writeU32(proc_ptr +% 0x28, mem.readU32(rec_base) -% delta);
    mem.writeU16(proc_ptr +% 0x20, tx);
    mem.writeU16(proc_ptr +% 0x22, ty);

    const ui_flag = mem.readU8(types.addr.battle_ui_state +% 0x47);
    mem.writeU8(proc_ptr +% 0x30, if (ui_flag == 0) apply_to_army else 0);
}


/// Spawn funds delta tick proc (`0x0802A000`).
pub fn spawnFundsDeltaTickProc() callconv(.c) void {
    if (!abi.enter(0x0802A000)) return;
    if (comptime hal.config.is_native) {
        spawnFundsDeltaTickProcNative(
            mem.readU16(rt.r[0]),
            mem.readU16(rt.r[0] +% 2),
            rt.r[2],
            @truncate(rt.r[3]),
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 24);
            abi.setRegNz(&rt.r[6], rt.r[3] >> 24);
            rt.r[0] = abi.read32(0x0802A048);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc_mod.spawnProcCall(0x0802A013)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(23);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.write32(rt.r[3] +% 0x24, rt.r[4]);
            rt.r[2] = abi.read32(0x0802A04C);
            rt.r[0] = abi.read32(0x0802A050);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write32(rt.r[3] +% 0x28, rt.r[0]);
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            abi.write16(rt.r[3] +% 0x20, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[5] +% 0x2);
            abi.write16(rt.r[3] +% 0x22, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0802A054);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x47, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x30, true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Return HUD panel width mode at tile `(x, y)`: `0` (empty), `1` (unit), `2` (transport/cargo) (`0x0802BAA4`).
pub fn getHudUnitPanelModeAtTileNative(x: u8, y: u8) u8 {
    const cam = mem.readU32(types.addr.camera_state_ptr);
    const row_off = mem.readU16(cam +% 0x4682 +% (@as(u32, y) << 1));
    const unit_idx = mem.readU8(cam +% 0x12 +% row_off +% x);
    if (unit_idx == 0) return 0;

    const unit_list_base = mem.unitListBase();
    const urec = mem.unitRecordAddr(unit_list_base, unit_idx);
    const diff: i32 = @bitCast(urec -% unit_list_base);
    const div12_hi: i32 = -%(diff *% @as(i32, 0x5555_5555));
    const unit_army_1based: u8 = @truncate(@as(u32, @bitCast((div12_hi >> 8) +% 1)));
    if (unit.records.canArmyTransportUnitNative(mem.readU8(urec), unit_army_1based)) {
        return 2;
    }
    if ((mem.readU8(urec +% 8) | mem.readU8(urec +% 7)) != 0) {
        return 2;
    }
    return 1;
}


/// Get HUD unit panel mode at tile (`0x0802BAA4`).
pub fn getHudUnitPanelModeAtTile() callconv(.c) void {
    if (!abi.enter(0x0802BAA4)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = getHudUnitPanelModeAtTileNative(@truncate(rt.r[0]), @truncate(rt.r[1]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            rt.r[2] = abi.read32(0x0802BACC);
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 23);
            rt.r[4] = abi.read32(0x0802BAD0);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[4], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x12, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(28);
            rt.r[1] = abi.read32(0x0802BB1C);
            rt.r[2] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[0], true);
            rt.cpuSub(&rt.r[1], rt.r[4], rt.r[1], true);
            abi.setRegNz(&rt.r[2], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[2] << 4);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[2] << 8);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 8));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.r[1] = abi.read32(0x0802BB20);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            if (!abi.call(unit.records.canArmyTransportUnit, 0x0802BB09)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        5 => {
            abi.fetches(7);
            rt.r[0] = abi.read8(rt.r[4] +% 0x8);
            rt.r[1] = abi.read8(rt.r[4] +% 0x7);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x2);
            continue :blk 4;
        },
        7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 4;
        },
        else => unreachable,
    }
}


/// Copy current cursor tile coordinates into HUD panel cached tile (`0x0802BB2C`).
pub fn syncHudCursorTileNative() void {
    mem.writeU8(types.addr.hud_panel_state +% 0x10, @truncate(mem.readU16(types.addr.cursor_tile_x)));
    mem.writeU8(types.addr.hud_panel_state +% 0x11, @truncate(mem.readU16(types.addr.cursor_tile_y)));
}


/// Sync HUD cursor tile (`0x0802BB2C`).
pub fn syncHudCursorTile() callconv(.c) void {
    if (!abi.enter(0x0802BB2C)) return;
    if (comptime hal.config.is_native) {
        syncHudCursorTileNative();
        abi.retLr();
        return;
    }
    abi.fetches(9);
    rt.r[2] = abi.read32(0x0802BB3C);
    rt.r[1] = abi.read32(0x0802BB40);
    rt.r[0] = abi.read16(rt.r[1] +% 0x0);
    abi.write8(rt.r[2] +% 0x10, @truncate(rt.r[0]));
    rt.r[0] = abi.read16(rt.r[1] +% 0x2);
    abi.write8(rt.r[2] +% 0x11, @truncate(rt.r[0]));
    rt.recompReturn(rt.r[14]);
    return;
}


/// Slide battle-info HUD panel toward the right side (`x = 0x94`) (`0x0802BB44`).
pub fn slideHudPanelLeftNative() void {
    const mode = getHudUnitPanelModeAtTileNative(
        mem.readU8(types.addr.hud_panel_state +% 0x10),
        mem.readU8(types.addr.hud_panel_state +% 0x11),
    );
    const width: i32 = mem.readI16(types.addr.hud_panel_widths_table +% (@as(u32, mode) << 1));
    const neg_w: i32 = @as(i16, @bitCast(@as(u16, @truncate(@as(u32, @bitCast(-%width))))));

    const cur_x = mem.readI32(types.addr.hud_panel_state +% 0xC);
    if (cur_x <= 3) {
        mem.writeU8(types.addr.hud_panel_state +% 0x8, 1);
        const next_x: i32 = if (cur_x > neg_w +% 1)
            cur_x -% @divTrunc(cur_x -% neg_w, 2)
        else
            0xF2;
        mem.writeU32(types.addr.hud_panel_state +% 0xC, @bitCast(next_x));
    }

    const x_after = mem.readI32(types.addr.hud_panel_state +% 0xC);
    if (x_after > 0x94) {
        const slide_in_x: i32 = if (x_after > 0x95)
            x_after -% @divTrunc(x_after -% 0x94, 2)
        else
            0x94;
        mem.writeU32(types.addr.hud_panel_state +% 0xC, @bitCast(slide_in_x));
        syncHudCursorTileNative();
    }

    if (mem.readI32(types.addr.hud_panel_state +% 0xC) == 0x94) {
        syncHudCursorTileNative();
    }
}


/// Slide HUD panel right (`0x0802BB44`).
pub fn slideHudPanelLeft() callconv(.c) void {
    if (!abi.enter(0x0802BB44)) return;
    if (comptime hal.config.is_native) {
        slideHudPanelLeftNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[4] = abi.read32(0x0802BB78);
            rt.r[5] = abi.read32(0x0802BB7C);
            rt.r[0] = abi.read8(rt.r[5] +% 0x10);
            rt.r[1] = abi.read8(rt.r[5] +% 0x11);
            if (!abi.call(getHudUnitPanelModeAtTile, 0x0802BB53)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 23);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.r[2] = abi.read32(rt.r[5] +% 0xC);
            rt.cpuSub(null, rt.r[2], 0x3, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[3] = abi.read32(0x0802BB9C);
            rt.r[2] = abi.read32(rt.r[3] +% 0xC);
            rt.cpuSub(null, rt.r[2], 0x94, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[5] +% 0x8, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x95, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0802BBC4);
            rt.r[0] = abi.read32(rt.r[0] +% 0xC);
            rt.cpuSub(null, rt.r[0], 0x94, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0xF2);
            continue :blk 12;
        },
        7 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[0], true);
            continue :blk 12;
        },
        8 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x94);
            continue :blk 13;
        },
        9 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x94, true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[0], true);
            continue :blk 13;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(syncHudCursorTile, 0x0802BBBF)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        12 => {
            abi.fetches(3);
            abi.write32(rt.r[5] +% 0xC, rt.r[0]);
            continue :blk 2;
        },
        13 => {
            abi.fetches(5);
            abi.write32(rt.r[3] +% 0xC, rt.r[0]);
            if (!abi.call(syncHudCursorTile, 0x0802BBB3)) return;
            continue :blk 5;
        },
        else => unreachable,
    }
}


/// Slide battle-info HUD panel toward the left side (`x = 3`) (`0x0802BBC8`).
pub fn slideHudPanelRightNative() void {
    const mode = getHudUnitPanelModeAtTileNative(
        mem.readU8(types.addr.hud_panel_state +% 0x10),
        mem.readU8(types.addr.hud_panel_state +% 0x11),
    );
    const width_sum: i32 = @as(i16, @bitCast(@as(u16, mem.readU16(types.addr.hud_panel_widths_table +% (@as(u32, mode) << 1)) +% 0x98)));

    const cur_x = mem.readI32(types.addr.hud_panel_state +% 0xC);
    if (cur_x > 0x93) {
        mem.writeU8(types.addr.hud_panel_state +% 0x8, 0);
        const next_x: i32 = if (cur_x < width_sum -% 1)
            cur_x -% @divTrunc(cur_x -% width_sum, 2)
        else
            -@as(i32, 0x5A);
        mem.writeU32(types.addr.hud_panel_state +% 0xC, @bitCast(next_x));
    }

    const x_after = mem.readI32(types.addr.hud_panel_state +% 0xC);
    if (x_after < 3) {
        const slide_in_x: i32 = if (x_after <= 1)
            x_after -% @divTrunc(x_after -% 3, 2)
        else
            3;
        mem.writeU32(types.addr.hud_panel_state +% 0xC, @bitCast(slide_in_x));
        syncHudCursorTileNative();
    }

    if (mem.readI32(types.addr.hud_panel_state +% 0xC) == 3) {
        syncHudCursorTileNative();
    }
}


/// Slide HUD panel left (`0x0802BBC8`).
pub fn slideHudPanelRight() callconv(.c) void {
    if (!abi.enter(0x0802BBC8)) return;
    if (comptime hal.config.is_native) {
        slideHudPanelRightNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[4] = abi.read32(0x0802BC00);
            rt.r[0] = abi.read8(rt.r[4] +% 0x10);
            rt.r[1] = abi.read8(rt.r[4] +% 0x11);
            if (!abi.call(getHudUnitPanelModeAtTile, 0x0802BBD5)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(0x0802BC04);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 23);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x98, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.r[2] = abi.read32(rt.r[4] +% 0xC);
            rt.cpuSub(null, rt.r[2], 0x93, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[3] = abi.read32(0x0802BC24);
            rt.r[2] = abi.read32(rt.r[3] +% 0xC);
            rt.cpuSub(null, rt.r[2], 0x2, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[4] +% 0x8, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0802BC4C);
            rt.r[0] = abi.read32(rt.r[0] +% 0xC);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        6 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x5A);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 12;
        },
        7 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[0], true);
            continue :blk 12;
        },
        8 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 13;
        },
        9 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x3, true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[0], true);
            continue :blk 13;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(syncHudCursorTile, 0x0802BC45)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        12 => {
            abi.fetches(3);
            abi.write32(rt.r[4] +% 0xC, rt.r[0]);
            continue :blk 2;
        },
        13 => {
            abi.fetches(5);
            abi.write32(rt.r[3] +% 0xC, rt.r[0]);
            if (!abi.call(syncHudCursorTile, 0x0802BC39)) return;
            continue :blk 5;
        },
        else => unreachable,
    }
}


/// Update which screen side the battle-info HUD panel slides toward based on cursor position (`0x0802BC50`).
pub fn updateHudPanelSideNative() void {
    const cx = mem.readU16(types.addr.cursor_tile_x);
    const cy = mem.readU16(types.addr.cursor_tile_y);
    const cam = mem.readU32(types.addr.camera_state_ptr);
    const rel_x: i16 = @bitCast(@as(u16, @truncate((cx << 4) -% mem.readU16(cam +% 4))));
    const rel_y: i16 = @bitCast(@as(u16, @truncate((cy << 4) -% mem.readU16(cam +% 6))));

    if (rel_y <= 0x30) {
        if (mem.readU8(types.addr.hud_panel_state +% 8) == 1) {
            slideHudPanelLeftNative();
        } else {
            slideHudPanelRightNative();
        }
    } else if (rel_x <= 0x7F) {
        slideHudPanelLeftNative();
    } else {
        slideHudPanelRightNative();
    }
}


/// Update HUD panel screen side (`0x0802BC50`).
pub fn updateHudPanelSide() callconv(.c) void {
    if (!abi.enter(0x0802BC50)) return;
    if (comptime hal.config.is_native) {
        updateHudPanelSideNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(20);
            abi.pushLr();
            rt.r[2] = abi.read32(0x0802BC84);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 4);
            rt.r[1] = abi.read32(0x0802BC88);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[3] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.r[2] = abi.read16(rt.r[2] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[2] << 4);
            rt.r[1] = abi.read16(rt.r[1] +% 0x6);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x30, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0802BC9C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x7F, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(slideHudPanelLeft, 0x0802BC99)) return;
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(slideHudPanelRight, 0x0802BCA5)) return;
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(slideHudPanelRight, 0x0802BC81)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(3);
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        8 => {
            abi.fetches(3);
            continue :blk 7;
        },
        else => unreachable,
    }
}


/// Draw a 1- or 2-digit number onto the HUD at `(x, y)` (`0x0802BEC8`).
pub fn drawHudTwoDigitNumberNative(x: u16, y: u16, val: i16) void {
    const oam_x: u32 = @as(u32, x) & 0x1FF;
    const oam_y: u32 = @bitCast(@as(i32, @as(i16, @bitCast(y | 0x400))));

    const ones = math.modSigned32(@as(i32, val), 10);
    const tile_ones: u16 = @truncate(@as(u32, @bitCast(ones +% 0x10)));
    rt.r[0] = oam_x;
    rt.r[1] = oam_y;
    rt.r[2] = types.addr.hud_digit_oam_table;
    rt.r[3] = tile_ones;
    _ = shared.callAbiPreservingLr(hw.callIwramHandler6725Abi, 0x0802BF11);

    const tens: i16 = @truncate(math.divSigned32(@as(i32, val), 10));
    if (tens != 0) {
        const tens_x: u32 = @as(u32, @bitCast(@as(i32, x) -% 7)) & 0x1FF;
        const tile_tens: u16 = @truncate(@as(u32, @bitCast(@as(i32, tens) +% 0x10)));
        rt.r[0] = tens_x;
        rt.r[1] = oam_y;
        rt.r[2] = types.addr.hud_digit_oam_table;
        rt.r[3] = tile_tens;
        _ = shared.callAbiPreservingLr(hw.callIwramHandler6725Abi, 0x0802BF35);
    }
}


/// Draw HUD two-digit number (`0x0802BEC8`).
pub fn drawHudTwoDigitNumber() callconv(.c) void {
    if (!abi.enter(0x0802BEC8)) return;
    if (comptime hal.config.is_native) {
        drawHudTwoDigitNumberNative(
            @truncate(rt.r[0]),
            @truncate(rt.r[1]),
            @truncate(@as(i32, @bitCast(rt.r[2]))),
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(29);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[0] = abi.read32(0x0802BF40);
            rt.r[8] = rt.r[0];
            rt.cpuAdd(&rt.r[5], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] & rt.r[0]);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[1], 16));
            rt.r[0] = abi.read32(0x0802BF44);
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.modSigned32Call(0x0802BEFF)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x10, true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[2] = rt.r[9];
            if (!hw.drawDispatchCall(0x0802BF11)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.divSigned32Call(0x0802BF19)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(8);
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        5 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[7], 0x7, true);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x10, true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[2] = rt.r[9];
            if (!hw.drawDispatchCall(0x0802BF35)) return;
            continue :blk 4;
        },
        else => unreachable,
    }
}


/// Draw a unit mini-card badge + sprite at HUD card slot `card_slot` (`0x0802BCFC`).
pub fn drawHudUnitMiniCardNative(
    x: u16,
    y: u16,
    unit_type: u16,
    army_slot: u16,
    has_cargo: u8,
    hp_val: u8,
    status_flags: u8,
    card_slot: u16,
) void {
    const slot_i32: i32 = @as(i16, @bitCast(card_slot));
    const army_i32: i32 = @as(i16, @bitCast(army_slot));
    const badge_vram_dst = types.addr.vram_obj_base +% (@as(u32, @bitCast((slot_i32 << 2) +% (army_i32 & 1) +% 0x15D)) << 5);

    var badge_count: u32 = 0;
    const can_transport = unit.records.canArmyTransportUnitNative(@truncate(unit_type), army_slot);
    if (can_transport) {
        rt.r[0] = types.addr.hud_badge_transport_tiles;
        rt.r[1] = badge_vram_dst;
        rt.r[2] = 0x20;
        _ = shared.callAbiPreservingLr(dma.enqueueOrCopyVblank, 0x0802BD81);
        badge_count = 1;
    } else {
        if (has_cargo != 0) {
            rt.r[0] = types.addr.hud_badge_cargo_tiles;
            rt.r[1] = badge_vram_dst;
            rt.r[2] = 0x20;
            _ = shared.callAbiPreservingLr(dma.enqueueOrCopyVblank, 0x0802BDBB);
            badge_count = 1;
        }
        if (hp_val != 0) {
            rt.r[0] = types.addr.hud_badge_hp_tiles;
            rt.r[1] = badge_vram_dst;
            rt.r[2] = 0x20;
            _ = shared.callAbiPreservingLr(dma.enqueueOrCopyVblank, 0x0802BDE1);
            badge_count +%= 1;
        }
        if ((status_flags & 0x20) != 0) {
            rt.r[0] = types.addr.hud_badge_sub_tiles;
            rt.r[1] = badge_vram_dst;
            rt.r[2] = 0x20;
            _ = shared.callAbiPreservingLr(dma.enqueueOrCopyVblank, 0x0802BE0B);
            badge_count +%= 1;
        }
    }

    const entity_base = mem.readU32(types.addr.entity_table_ptr);
    const co_id = mem.readU8(entity_base +% @as(u32, @bitCast(army_i32 *% 0x68)) +% 0x1A);
    rt.r[0] = co_id;
    _ = shared.callAbiPreservingLr(unit.records.getUnitDescriptorEntry, 0x0802BE21);
    const gfx_base = rt.r[0];

    rt.r[0] = @bitCast(army_i32);
    _ = shared.callAbiPreservingLr(co.coLookupRosterSlotAAbi, 0x0802BE29);
    const palette_variant: i32 = @as(u8, @truncate(rt.r[0]));

    const unit_type_i32: i32 = @as(i16, @bitCast(unit_type));
    const lut_off: u32 = @bitCast((unit_type_i32 << 1) +% ((palette_variant +% 1) *% 0x32));
    const tile_idx = mem.readU16(types.addr.unit_map_tile_base_table +% lut_off);
    const sprite_src = gfx_base +% (@as(u32, tile_idx) << 7);
    const sprite_dst = types.addr.vram_hud_minicard_dst +% @as(u32, @bitCast(slot_i32 << 7));
    rt.r[0] = sprite_src;
    rt.r[1] = sprite_dst;
    rt.r[2] = 0x80;
    _ = shared.callAbiPreservingLr(dma.enqueueOrCopyVblank, 0x0802BE53);

    const oam_table = if (badge_count != 0) types.addr.hud_minicard_oam_badge else types.addr.hud_minicard_oam_plain;
    const oam_ptr = mem.readU32(oam_table +% @as(u32, @bitCast((army_i32 -% 1) << 2)));
    const attr_tile: u16 = @truncate(@as(u32, @bitCast(slot_i32 << 2)) | 0xFFFF_F000);
    rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(x))));
    rt.r[1] = @bitCast(@as(i32, @as(i16, @bitCast(y))) | 0x400);
    rt.r[2] = oam_ptr;
    rt.r[3] = attr_tile;
    _ = shared.callAbiPreservingLr(hw.callIwramHandler6725Abi, 0x0802BEB1);
}


/// Draw HUD unit mini-card (`0x0802BCFC`).
pub fn drawHudUnitMiniCard() callconv(.c) void {
    if (!abi.enter(0x0802BCFC)) return;
    if (comptime hal.config.is_native) {
        drawHudUnitMiniCardNative(
            @truncate(rt.r[0]),
            @truncate(rt.r[1]),
            @truncate(rt.r[2]),
            @truncate(rt.r[3]),
            @truncate(mem.readU32(rt.r[13])),
            @truncate(mem.readU32(rt.r[13] +% 4)),
            @truncate(mem.readU32(rt.r[13] +% 8)),
            @truncate(mem.readU32(rt.r[13] +% 0xC)),
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(39);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0xC;
            rt.r[4] = abi.read32(rt.r[13] +% 0x2C);
            rt.r[5] = abi.read32(rt.r[13] +% 0x30);
            rt.r[6] = abi.read32(rt.r[13] +% 0x34);
            rt.r[7] = abi.read32(rt.r[13] +% 0x38);
            rt.r[8] = rt.r[7];
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.write32(rt.r[13] +% 0x8, rt.r[2]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[4], rt.r[4] << 24);
            abi.setRegNz(&rt.r[7], rt.r[4] >> 24);
            abi.setRegNz(&rt.r[5], rt.r[5] << 24);
            abi.setRegNz(&rt.r[5], rt.r[5] >> 24);
            rt.r[10] = rt.r[5];
            abi.setRegNz(&rt.r[6], rt.r[6] << 24);
            abi.setRegNz(&rt.r[6], rt.r[6] >> 24);
            rt.r[9] = rt.r[6];
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[8] = rt.r[1];
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(11);
            rt.r[2] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[2] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[1] = abi.read32(0x0802BD88);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.r[3] << 16);
            abi.setRegNz(&rt.r[2], rt.r[4] >> 16);
            if (!abi.call(unit.records.canArmyTransportUnit, 0x0802BD5B)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[7], 0x1);
            continue :blk 1;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(0x0802BD8C);
            abi.setRegNz(&rt.r[4], rt.r[6] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[4], 14));
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[5], 16));
            abi.setRegNz(&rt.r[3], 0x1);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[3]);
            rt.r[3] = abi.read32(0x0802BD90);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.r[7] = abi.read32(0x0802BD94);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.enqueueOrCopyAbiCall(0x0802BD81)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[6], rt.r[6] << 16);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[8] = rt.r[0];
            rt.cpuAdd(&rt.r[6], rt.r[4], 0x0, true);
            continue :blk 9;
        },
        7 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(0x0802BE5C);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[6], 14));
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[5], 16));
            abi.setRegNz(&rt.r[3], 0x1);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[3]);
            rt.r[3] = abi.read32(0x0802BE60);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.r[7] = abi.read32(0x0802BE64);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.enqueueOrCopyAbiCall(0x0802BDBB)) return;
            continue :blk 10;
        },
        8 => {
            abi.fetches(5);
            rt.r[1] = rt.r[10];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            rt.r[0] = abi.read32(0x0802BE70);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1A);
            if (!abi.call(unit.records.getUnitDescriptorEntry, 0x0802BE21)) return;
            continue :blk 13;
        },
        10 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[8] = rt.r[0];
            continue :blk 8;
        },
        11 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(0x0802BE68);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[6], 14));
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[5], 16));
            abi.setRegNz(&rt.r[3], 0x1);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[3]);
            rt.r[3] = abi.read32(0x0802BE60);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.r[7] = abi.read32(0x0802BE64);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.enqueueOrCopyAbiCall(0x0802BDE1)) return;
            continue :blk 14;
        },
        12 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(co.coLookupRosterSlotAAbi, 0x0802BE29)) return;
            continue :blk 16;
        },
        14 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[8] +%= rt.r[0];
            continue :blk 12;
        },
        15 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(0x0802BE6C);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[6], 14));
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[5], 16));
            abi.setRegNz(&rt.r[3], 0x1);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[3]);
            rt.r[3] = abi.read32(0x0802BE60);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.r[7] = abi.read32(0x0802BE64);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.enqueueOrCopyAbiCall(0x0802BE0B)) return;
            continue :blk 17;
        },
        16 => {
            abi.fetches(23);
            rt.r[3] = abi.read32(0x0802BE74);
            rt.r[2] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[1], rt.r[2] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 15));
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[2], 0x32);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 7);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[6], 9));
            rt.r[3] = abi.read32(0x0802BE78);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.enqueueOrCopyAbiCall(0x0802BE53)) return;
            continue :blk 18;
        },
        17 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[8] +%= rt.r[0];
            continue :blk 9;
        },
        18 => {
            abi.fetches(5);
            rt.r[7] = rt.r[8];
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        19 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x0802BE7C);
            continue :blk 21;
        },
        20 => {
            abi.fetches(3);
            rt.r[1] = abi.read32(0x0802BEC0);
            continue :blk 21;
        },
        21 => {
            abi.fetches(25);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 3);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            rt.r[5] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[1], rt.r[5] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[6], 14));
            rt.r[7] = abi.read32(0x0802BEC4);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[2]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x0802BEB1)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(10);
            rt.r[13] +%= 0xC;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Initialize HUD panel slide state and cursor tile side (`0x0802BF70`).
pub fn initHudPanelStateNative() void {
    const cx = mem.readU16(types.addr.cursor_tile_x);
    const cy = mem.readU16(types.addr.cursor_tile_y);
    if (cx > 7) {
        mem.writeU8(types.addr.hud_panel_state +% 8, 0);
        mem.writeU32(types.addr.hud_panel_state +% 4, 3);
        mem.writeU32(types.addr.hud_panel_state +% 0xC, 3);
    } else {
        mem.writeU8(types.addr.hud_panel_state +% 0, 1);
        mem.writeU32(types.addr.hud_panel_state +% 4, 0xA0);
        mem.writeU32(types.addr.hud_panel_state +% 0xC, 0x94);
    }
    mem.writeU8(types.addr.hud_panel_state +% 0x10, @truncate(cx));
    mem.writeU8(types.addr.hud_panel_state +% 0x11, @truncate(cy));
}


/// Init HUD panel state (`0x0802BF70`).
pub fn initHudPanelState() callconv(.c) void {
    if (!abi.enter(0x0802BF70)) return;
    if (comptime hal.config.is_native) {
        initHudPanelStateNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0802BF8C);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x7, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0802BFAC);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x8, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[1], 0x3);
            abi.write32(rt.r[0] +% 0x4, rt.r[1]);
            abi.write32(rt.r[0] +% 0xC, rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            continue :blk 3;
        },
        2 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x0802BF90);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0xA0);
            abi.write32(rt.r[1] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x94);
            abi.write32(rt.r[1] +% 0xC, rt.r[0]);
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            abi.write8(rt.r[1] +% 0x10, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[2] +% 0x2);
            abi.write8(rt.r[1] +% 0x11, @truncate(rt.r[0]));
            rt.recompReturn(rt.r[14]);
            return;
        },
        else => unreachable,
    }
}


/// Draw battle preview damage percentage text on HUD when attack-target cursor is active (`0x0802B7D4`).
pub fn drawHudUnitPreviewTextNative(x: i16, y: i16, side: i16) void {
    _ = shared.callAbiPreservingLr(proc.fadeProgressQueryAbi, 0x0802B7EF);
    const rank_off: i8 = @bitCast(@as(u8, @truncate(rt.r[0])));

    rt.r[0] = types.addr.attack_target_cursor_proc_def;
    _ = shared.callAbiPreservingLr(proc_mod.procFindSlotByScriptDefAbi, 0x0802B7FB);
    if (@as(i8, @truncate(@as(i32, @bitCast(rt.r[0])))) == -1) return;

    const selected_idx = mem.readU8(types.addr.selected_unit_idx);
    const cam = mem.readU32(types.addr.camera_state_ptr);
    const cx = mem.readU16(types.addr.cursor_tile_x);
    const cy = mem.readU16(types.addr.cursor_tile_y);
    const row_off = mem.readU16(cam +% 0x4682 +% (@as(u32, cy) << 1));
    const target_idx = mem.readU8(cam +% 0x12 +% row_off +% cx);

    rt.r[0] = selected_idx;
    rt.r[1] = target_idx;
    rt.r[2] = types.addr.unit_move_target;
    _ = shared.callAbiPreservingLr(battle.scene_ui.battleSimulateCombatPairAAbi, 0x0802B82D);

    const card_off = mem.readI16(types.addr.hud_card_x_offsets_table +% 2 +% @as(u32, @bitCast(@as(i32, side) *% 6)));
    const text_x: i32 = @as(i32, x) +% @as(i32, card_off) +% 0x1B;
    const text_y: i32 = @as(i32, y) -% (@as(i32, rank_off) +% 0x14);
    const dmg_pct = mem.readI16(types.addr.battle_ctx_attacker +% 0x14);

    rt.r[0] = @bitCast(text_x);
    rt.r[1] = @bitCast(text_y);
    rt.r[2] = @bitCast(@as(i32, dmg_pct));
    rt.r[3] = 0x127;
    _ = shared.callAbiPreservingLr(campaign.scoring.campaignApplyCursorAndDrawSpriteAbi, 0x0802B865);
}


/// Draw HUD unit preview text (`0x0802B7D4`).
pub fn drawHudUnitPreviewText() callconv(.c) void {
    if (!abi.enter(0x0802B7D4)) return;
    if (comptime hal.config.is_native) {
        drawHudUnitPreviewTextNative(
            @truncate(@as(i32, @bitCast(rt.r[0]))),
            @truncate(@as(i32, @bitCast(rt.r[1]))),
            @truncate(@as(i32, @bitCast(rt.r[2]))),
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[8] = rt.r[1];
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[5], rt.r[2] >> 16);
            if (!abi.call(proc.fadeProgressQueryAbi, 0x0802B7EF)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[9] = rt.r[0];
            rt.r[0] = abi.read32(0x0802B870);
            if (!proc_mod.allocProcSlotCall(0x0802B7FB)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(8);
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        4 => {
            abi.fetches(21);
            rt.r[0] = abi.read32(0x0802B874);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x0802B878);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.r[4] = abi.read32(0x0802B87C);
            rt.r[1] = abi.read16(rt.r[4] +% 0x2);
            abi.setRegNz(&rt.r[3], rt.r[1] << 1);
            rt.r[7] = abi.read32(0x0802B880);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[7], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.r[4] = abi.read16(rt.r[4] +% 0x0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x12, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            rt.r[2] = abi.read32(0x0802B884);
            if (!abi.call(battle.scene_ui.battleSimulateCombatPairAAbi, 0x0802B82D)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(30);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[3] = abi.read32(0x0802B888);
            abi.setRegNz(&rt.r[2], rt.r[5] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1B, true);
            rt.r[3] = rt.r[8];
            abi.setRegNz(&rt.r[1], rt.r[3] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[7] = rt.r[9];
            abi.setRegNz(&rt.r[2], rt.r[7] << 24);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 24));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x14, true);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[2] = abi.read32(0x0802B88C);
            abi.setRegNz(&rt.r[3], 0x14);
            rt.r[2] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.r[3] = abi.read32(0x0802B890);
            if (!abi.call(campaign.scoring.campaignApplyCursorAndDrawSpriteAbi, 0x0802B865)) return;
            continue :blk 3;
        },
        else => unreachable,
    }
}


/// Draw army summary icons and unit counts onto HUD overlay when attack cursor is inactive (`0x0802B894`).
pub fn drawHudArmySummaryNative(x: i16, y: i16, side: i16) void {
    rt.r[0] = types.addr.attack_target_cursor_proc_def;
    _ = shared.callAbiPreservingLr(proc_mod.procFindSlotByScriptDefAbi, 0x0802B8B5);
    if (@as(i8, @truncate(@as(i32, @bitCast(rt.r[0])))) != -1) return;

    const remaining_cap = mem.readU8(types.addr.battle_ui_state +% 0x31);
    const summary_enabled = mem.readU8(types.addr.battle_ui_state +% 0x30);
    if (remaining_cap == 0 and summary_enabled == 0) return;

    var y_off: i8 = 7;
    var army_i: i8 = 4;
    const x_i32: i32 = x;
    const y_i32: i32 = y;
    const side_x_off = mem.readU16(types.addr.hud_card_x_offsets_table +% @as(u32, @bitCast(@as(i32, side) *% 6)));

    while (army_i >= 1) : (army_i -= 1) {
        if (unit.records.isArmyAliveNative(@bitCast(army_i)) == 0) continue;

        const icon_x: u32 = @as(u32, @bitCast(@as(i32, side_x_off) +% x_i32 +% 4)) & 0x1FF;
        const icon_y: u32 = @as(u32, @bitCast(y_i32 -% @as(i32, y_off))) & 0xFF;
        const tile: u16 = @truncate(((@as(u32, @intCast(army_i)) +% 8) << 12) | 0x302);
        rt.r[0] = icon_x;
        rt.r[1] = icon_y;
        rt.r[2] = types.addr.hud_summary_icon_oam;
        rt.r[3] = tile;
        _ = shared.callAbiPreservingLr(hw.callIwramHandler6725Abi, if (remaining_cap != 0) @as(u32, 0x0802B93F) else @as(u32, 0x0802BA47));

        const num_x: u16 = @truncate(@as(u32, @bitCast(@as(i32, side_x_off) +% x_i32 +% 0x15)));
        const entity_rec = mem.readU32(types.addr.entity_table_ptr) +% (@as(u32, @intCast(army_i)) *% 0x68);
        const raw_cnt: i32 = mem.readU8(entity_rec +% 0x10);
        const count_val: i16 = if (remaining_cap != 0)
            @truncate(@as(i32, mem.readU8(types.addr.battle_ui_state +% 0x31)) -% raw_cnt)
        else
            @truncate(raw_cnt);
        const num_y: u16 = @truncate(@as(u32, @bitCast(y_i32 -% @as(i32, y_off))));
        drawHudTwoDigitNumberNative(num_x, num_y, count_val);

        y_off +%= 7;
    }

    if (remaining_cap != 0) {
        const hdr_x: u32 = @as(u32, @bitCast(@as(i32, side_x_off) +% x_i32 +% 1)) & 0x1FF;
        const hdr_y: u32 = @as(u32, @bitCast(y_i32 -% @as(i32, y_off))) & 0xFF;
        rt.r[0] = hdr_x;
        rt.r[1] = hdr_y;
        rt.r[2] = types.addr.hud_summary_header_oam;
        rt.r[3] = 0x1304;
        _ = shared.callAbiPreservingLr(hw.callIwramHandler6725Abi, 0x0802B9B3);
    }
}


/// Draw HUD army summary (`0x0802B894`).
pub fn drawHudArmySummary() callconv(.c) void {
    if (!abi.enter(0x0802B894)) return;
    if (comptime hal.config.is_native) {
        drawHudArmySummaryNative(
            @truncate(@as(i32, @bitCast(rt.r[0]))),
            @truncate(@as(i32, @bitCast(rt.r[1]))),
            @truncate(@as(i32, @bitCast(rt.r[2]))),
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x14;
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[4], rt.r[2] >> 16);
            rt.r[0] = abi.read32(0x0802B9B4);
            if (!proc_mod.allocProcSlotCall(0x0802B8B5)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x0802B9B8);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x31, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            continue :blk 6;
        },
        4 => {
            abi.fetches(3);
            continue :blk 7;
        },
        5 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[6], 0x7);
            abi.setRegNz(&rt.r[1], 0x4);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.write32(rt.r[13] +% 0xC, rt.r[4]);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            rt.r[10] = rt.r[5];
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.r[9] = rt.r[4];
            continue :blk 8;
        },
        6 => {
            abi.fetches(10);
            rt.r[13] +%= 0x14;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        7 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[7], rt.r[1] << 24);
            abi.setRegNz(&rt.r[0], rt.r[7] >> 24);
            if (!abi.call(unit.records.isArmyAlive, 0x0802B8F3)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[6], 0x7);
            abi.setRegNz(&rt.r[1], 0x4);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[9] = rt.r[0];
            continue :blk 11;
        },
        10 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[7], rt.r[1] << 24);
            abi.setRegNz(&rt.r[0], rt.r[7] >> 24);
            if (!abi.call(unit.records.isArmyAlive, 0x0802B9FB)) return;
            continue :blk 14;
        },
        12 => {
            abi.fetches(37);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[4], rt.r[1] << 1);
            rt.r[4] +%= rt.r[9];
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            rt.r[2] = abi.read32(0x0802B9BC);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.r[0] +%= rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            rt.r[3] = abi.read32(0x0802B9C0);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[6], rt.r[6] << 24);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[6], 24));
            abi.write32(rt.r[13] +% 0x10, rt.r[6]);
            rt.r[6] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[6], 16));
            rt.r[1] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuSub(&rt.r[5], rt.r[5], rt.r[1], true);
            abi.setRegNz(&rt.r[2], 0xFF);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[7], 24));
            rt.r[8] = rt.r[2];
            rt.r[3] = rt.r[8];
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x8, true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 12);
            rt.r[6] = abi.read32(0x0802B9C4);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[2]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[2] = abi.read32(0x0802B9C8);
            if (!hw.drawDispatchCall(0x0802B93F)) return;
            continue :blk 15;
        },
        13 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        15 => {
            abi.fetches(24);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.r[0] +%= rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x15, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.r[5] >> 16);
            rt.r[2] = abi.read32(0x0802B9B8);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x31, true);
            rt.r[1] = abi.read32(0x0802B9CC);
            rt.r[3] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.r[1] = abi.read8(rt.r[1] +% 0x10);
            rt.cpuSub(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(drawHudTwoDigitNumber, 0x0802B96B)) return;
            continue :blk 19;
        },
        16 => {
            abi.fetches(28);
            rt.r[2] = abi.read32(0x0802B9BC);
            rt.r[3] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[3], 16));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[4] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[4], 16));
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[2] = abi.read32(0x0802B9C0);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[2], rt.r[6] << 24);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 24));
            rt.r[3] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[3], 16));
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            rt.r[2] = abi.read32(0x0802B9D0);
            rt.r[3] = abi.read32(0x0802B9D4);
            if (!hw.drawDispatchCall(0x0802B9B3)) return;
            continue :blk 20;
        },
        17 => {
            abi.fetches(37);
            rt.r[4] = rt.r[9];
            abi.setRegNz(&rt.r[5], rt.r[4] << 1);
            rt.r[5] +%= rt.r[9];
            abi.setRegNz(&rt.r[5], rt.r[5] << 1);
            rt.r[0] = abi.read32(0x0802BA90);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            rt.r[0] +%= rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            rt.r[2] = abi.read32(0x0802BA94);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[6], rt.r[6] << 24);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[6], 24));
            abi.write32(rt.r[13] +% 0x10, rt.r[6]);
            rt.r[3] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.r[3] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.cpuSub(&rt.r[4], rt.r[4], rt.r[6], true);
            abi.setRegNz(&rt.r[2], 0xFF);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[7], 24));
            rt.r[8] = rt.r[6];
            rt.r[3] = rt.r[8];
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x8, true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 12);
            rt.r[6] = abi.read32(0x0802BA98);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[2]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[2] = abi.read32(0x0802BA9C);
            if (!hw.drawDispatchCall(0x0802BA47)) return;
            continue :blk 21;
        },
        18 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[4], 0xFF);
            abi.setRegNz(&rt.r[4], rt.r[4] << 24);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 6;
        },
        19 => {
            abi.fetches(6);
            rt.r[6] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x7, true);
            abi.setRegNz(&rt.r[6], rt.r[6] << 24);
            abi.setRegNz(&rt.r[6], rt.r[6] >> 24);
            continue :blk 13;
        },
        20 => {
            abi.fetches(3);
            continue :blk 6;
        },
        21 => {
            abi.fetches(20);
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            rt.r[0] +%= rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x15, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.r[1] = abi.read32(0x0802BAA0);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[3] = rt.r[8];
            abi.setRegNz(&rt.r[3], rt.r[3] *% rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x10);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(drawHudTwoDigitNumber, 0x0802BA6B)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(6);
            rt.r[6] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x7, true);
            abi.setRegNz(&rt.r[6], rt.r[6] << 24);
            abi.setRegNz(&rt.r[6], rt.r[6] >> 24);
            continue :blk 18;
        },
        else => unreachable,
    }
}
